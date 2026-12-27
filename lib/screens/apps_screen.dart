import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';
import '../auth_provider.dart';
import '../data_providers.dart';
import '../l10n.dart';
import '../widgets/error_view.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/adjust_time_dialog.dart';
import '../widgets/board.dart';
import '../widgets/daily_limits_editor.dart';

/// Translated name for a predefined group the parents haven't renamed.
String groupLabel(AppLocalizations l, AppGroup g) {
  const defaults = {
    'games': 'Games',
    'browsers': 'Web browsers',
    'tools': 'Tools',
    'system': 'System',
    'blocked': 'Blocked',
  };
  if (g.builtin != null && defaults[g.builtin] == g.name) {
    return switch (g.builtin) {
      'games' => l.groupGames,
      'browsers' => l.groupBrowsers,
      'tools' => l.groupTools,
      'system' => l.groupSystem,
      _ => l.blocked,
    };
  }
  return g.name;
}

/// "45m of 1h today", "45m today", or "Blocked today".
String groupUsage(AppLocalizations l, AppGroup g, int weekday) {
  final used = formatMinutes(g.todaySeconds ~/ 60);
  final limit = g.limitOn(weekday);
  if (limit == null) return l.usedToday(used);
  if (limit == 0) return l.blockedToday;
  return l.usedOfToday(used, formatMinutes(limit + g.adjustmentToday));
}

/// Shared API plumbing for the apps screen and the group sheet.
mixin _AppsActions<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  String get profileId;

  void snack(String msg, {bool error = false, SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        action: action,
        // with an Undo action Flutter keeps it until dismissed; let it time out
        persist: false,
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      ));
  }

  void reload() {
    ref.invalidate(appsBoardProvider(profileId));
    ref.invalidate(appApprovalsProvider(profileId));
    ref.invalidate(appRequestsProvider);
  }

  /// Runs [f]; false (after telling the parent) when it failed.
  Future<bool> run(Future<void> Function(ApiClient c) f) async {
    try {
      await f(ref.read(apiClientProvider));
      reload();
      return true;
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } on ApiException catch (e) {
      snack(e.message, error: true);
    } catch (_) {
      if (mounted) snack(AppLocalizations.of(context).boardError, error: true);
    }
    return false;
  }
}

class AppsScreen extends ConsumerStatefulWidget {
  final String profileId;
  final String profileName;
  const AppsScreen({super.key, required this.profileId, required this.profileName});

  @override
  ConsumerState<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends ConsumerState<AppsScreen> with _AppsActions {
  @override
  String get profileId => widget.profileId;

  ScaffoldMessengerState? _messenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    // an "Undo" for this screen means nothing on the next one
    _messenger?.hideCurrentSnackBar();
    super.dispose();
  }

  String get _base => '/profiles/${widget.profileId}';

  /// Puts [app] into [groupId], or with null takes it out of every group
  /// (allowed, no limits). Taking it out of one group can let another pick it
  /// up by category or prefix (Steam…), so repeat until it's free — the same
  /// loop the web UI runs.
  Future<void> _move(AppEntry app, String? groupId, {bool undoable = true}) async {
    final l = AppLocalizations.of(context);
    final from = app.groupId;
    if (from == groupId) return;
    final ok = await run((c) async {
      if (groupId != null) {
        await c.post('$_base/app-groups/$groupId/membership',
            {'app_id': app.appId, 'member': true});
        return;
      }
      String? group = from;
      for (var i = 0; i < 5 && group != null; i++) {
        await c.post('$_base/app-groups/$group/membership',
            {'app_id': app.appId, 'member': false});
        final board = AppsBoard.fromJson(await c.get('$_base/apps') as Map<String, dynamic>);
        group = board.app(app.appId)?.groupId;
      }
    });
    if (!ok || !mounted) return;
    final group = ref
        .read(appsBoardProvider(widget.profileId))
        .valueOrNull
        ?.groups
        .where((g) => g.id == groupId)
        .firstOrNull;
    final target = groupId == null
        ? l.allowed
        : (group == null ? '' : groupLabel(l, group));
    snack(
      l.boardMoved(app.name, target),
      action: undoable
          ? SnackBarAction(
              label: l.undo,
              onPressed: () => _move(
                  AppEntry(appId: app.appId, name: app.name, groupId: groupId), from,
                  undoable: false),
            )
          : null,
    );
  }

  Future<void> _decide(AppEntry app, bool approve) async {
    await run((c) => c.post('$_base/app-approvals/decision',
        {'app_id': app.appId, 'approve': approve}));
  }

  Future<void> _setBlockNew(bool on, AppsBoard board) async {
    final l = AppLocalizations.of(context);
    if (on && board.apps.isEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.blockNewApps),
          content: Text(l.blockNewConfirmEmpty),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.confirm)),
          ],
        ),
      );
      if (ok != true) return;
    }
    final saved = await run((c) => c.put('$_base/app-approvals/mode', {'enabled': on}));
    if (saved) snack(on ? l.blockNewOn : l.blockNewOff);
  }

  Future<String?> _askName(String title, String initial) {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(l.save)),
        ],
      ),
    );
  }

  Future<void> _newGroupWith(AppEntry app) async {
    final l = AppLocalizations.of(context);
    final name = await _askName(l.newGroup, l.newGroupName);
    if (name == null || name.isEmpty) return;
    String? gid;
    final ok = await run((c) async {
      final r = await c.post('$_base/app-groups', {'name': name}) as Map<String, dynamic>;
      gid = r['id'] as String;
      await c.post('$_base/app-groups/$gid/membership', {'app_id': app.appId, 'member': true});
    });
    if (ok) snack(l.boardMoved(app.name, name));
  }

  Future<void> _appActions(AppEntry app, AppsBoard board, Set<String> pending) async {
    final l = AppLocalizations.of(context);
    final blocked = board.blockedGroup;
    final isNew = pending.contains(app.appId);
    final current = app.groupId == null
        ? l.allowed
        : groupLabel(l, board.groups.firstWhere((g) => g.id == app.groupId,
            orElse: () => AppGroup(id: '', name: '?')));
    final actions = <(IconData, String, String)>[
      if (isNew) ...[
        (Icons.check_circle_outline, l.allow, 'approve'),
        (Icons.block, l.keepBlocked, 'deny'),
      ] else ...[
        if (app.groupId != null) (Icons.check_circle_outline, l.allowNoLimit, 'allowed'),
        if (blocked != null && app.groupId != blocked.id) (Icons.block, l.block, blocked.id),
      ],
      for (final g in board.groups.where((g) => !g.isBlocked && g.id != app.groupId))
        (Icons.timer_outlined, l.moveToGroup(groupLabel(l, g)), g.id),
      (Icons.create_new_folder_outlined, l.newGroupEllipsis, '+new'),
    ];
    final v = await showTileActions<String>(
      context,
      title: app.name,
      subtitle: '${l.nowIn(current)}'
          '${app.todaySeconds > 0 ? ' · ${l.usedToday(formatMinutes(app.todaySeconds ~/ 60))}' : ''}',
      actions: actions,
    );
    if (v == null || !mounted) return;
    switch (v) {
      case 'approve':
        await _decide(app, true);
      case 'deny':
        await _decide(app, false);
      case 'allowed':
        await _move(app, null);
      case '+new':
        await _newGroupWith(app);
      default:
        await _move(app, v);
    }
  }

  Future<void> _openGroup(AppGroup group, AppsBoard board) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => GroupSheet(
        profileId: widget.profileId,
        groupId: group.id,
        onRename: (g) async {
          final l = AppLocalizations.of(context);
          final name = await _askName(l.rename, groupLabel(l, g));
          if (name == null || name.isEmpty) return;
          await run((c) => c.patch('$_base/app-groups/${g.id}', {'name': name}));
        },
        onDelete: (g) async {
          final l = AppLocalizations.of(context);
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l.deleteGroupTitle(groupLabel(l, g))),
              content: Text(l.deleteGroupBody),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
              ],
            ),
          );
          if (ok != true) return false;
          return run((c) => c.delete('$_base/app-groups/${g.id}'));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final boardAsync = ref.watch(appsBoardProvider(widget.profileId));
    final approvals = ref.watch(appApprovalsProvider(widget.profileId)).valueOrNull;
    final pending = approvals?.pending ?? const <String>{};

    return Scaffold(
      appBar: AppBar(title: Text(l.appsOf(widget.profileName))),
      body: RefreshIndicator(
        onRefresh: () async => reload(),
        child: boardAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            Padding(padding: const EdgeInsets.all(16), child: ErrorView(error: e, onRetry: reload)),
          ]),
          data: (board) {
            if (board == null) {
              return ListView(children: [
                Padding(padding: const EdgeInsets.all(16), child: Text(l.appsUnsupported)),
              ]);
            }
            final blocked = board.blockedGroup;
            final newApps = board.apps.where((a) => pending.contains(a.appId)).toList();

            Widget tile(AppEntry a) => BoardTile<AppEntry>(
                  data: a,
                  label: a.name,
                  subtitle: a.subtitle,
                  badge: pending.contains(a.appId) ? l.newBadge : null,
                  onTap: () => _appActions(a, board, pending),
                );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (approvals != null)
                  Card(
                    child: SwitchListTile(
                      secondary: const Icon(Icons.new_releases_outlined),
                      title: Text(l.blockNewApps),
                      subtitle: Text(
                        approvals.enabled ? l.blockNewHintOn : l.blockNewHintOff,
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: approvals.enabled,
                      onChanged: (v) => _setBlockNew(v, board),
                    ),
                  ),
                if (newApps.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Card(
                    color: cs.tertiaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.newAppsBlocked(newApps.length),
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: cs.onTertiaryContainer)),
                          for (final a in newApps)
                            _NewAppRow(
                              name: a.name,
                              onAllow: () => _decide(a, true),
                              onKeep: () => _decide(a, false),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(l.appsHint, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                const SizedBox(height: 12),
                if (blocked != null) ...[
                  BoardBox<AppEntry>(
                    accent: cs.error,
                    icon: Icons.block,
                    title: l.blocked,
                    subtitle: approvals?.enabled == true ? l.blockedNewHere : null,
                    tiles: board.appsIn(blocked.id).map(tile).toList(),
                    emptyText: l.appsEmptyBlocked,
                    canAccept: (a) => a.groupId != blocked.id,
                    onDrop: (a) => _move(a, blocked.id),
                  ),
                  const SizedBox(height: 10),
                ],
                for (final g in board.groups.where((g) => !g.isBlocked)) ...[
                  BoardBox<AppEntry>(
                    accent: hueFor(g.id),
                    icon: Icons.timer_outlined,
                    title: groupLabel(l, g),
                    subtitle: groupUsage(l, g, board.weekday),
                    tiles: board.appsIn(g.id).map(tile).toList(),
                    emptyText: l.appsEmptyGroup,
                    canAccept: (a) => a.groupId != g.id,
                    onDrop: (a) => _move(a, g.id),
                    onHeaderTap: () => _openGroup(g, board),
                  ),
                  const SizedBox(height: 10),
                ],
                BoardBox<AppEntry>(
                  accent: Colors.green,
                  icon: Icons.check_circle_outline,
                  title: l.allowed,
                  subtitle: l.appsAllowedHint,
                  tiles: board.appsIn(null).map(tile).toList(),
                  emptyText: board.apps.isEmpty ? l.appsNoneYet : l.appsEmptyAllowed,
                  canAccept: (a) => a.groupId != null,
                  onDrop: (a) => _move(a, null),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NewAppRow extends StatelessWidget {
  final String name;
  final VoidCallback onAllow;
  final VoidCallback onKeep;
  const _NewAppRow({required this.name, required this.onAllow, required this.onKeep});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        TextButton(onPressed: onKeep, child: Text(l.keepBlocked)),
        FilledButton(onPressed: onAllow, child: Text(l.allow)),
      ],
    );
  }
}

/// One group's settings: today's time and extra time, the daily limit per
/// weekday, rename and delete. Reads the group live from the board provider so
/// it updates after each save.
class GroupSheet extends ConsumerStatefulWidget {
  final String profileId;
  final String groupId;
  final Future<void> Function(AppGroup) onRename;
  final Future<bool> Function(AppGroup) onDelete;

  const GroupSheet({
    super.key,
    required this.profileId,
    required this.groupId,
    required this.onRename,
    required this.onDelete,
  });

  @override
  ConsumerState<GroupSheet> createState() => _GroupSheetState();
}

class _GroupSheetState extends ConsumerState<GroupSheet> with _AppsActions {
  int _extraPending = 0;
  bool _applying = false;

  @override
  String get profileId => widget.profileId;

  Future<void> _applyExtra(AppsBoard board) async {
    final l = AppLocalizations.of(context);
    setState(() => _applying = true);
    final ok = await run((c) => c.post('/profiles/${widget.profileId}/app-group-adjustments', {
          'group_id': widget.groupId,
          'minutes': _extraPending,
          if (board.today.isNotEmpty) 'date': board.today,
        }));
    if (!mounted) return;
    setState(() {
      _applying = false;
      if (ok) _extraPending = 0;
    });
    if (ok) snack(l.timeAdjusted);
  }

  Future<void> _saveLimits(List<DailyLimit> limits) async {
    final l = AppLocalizations.of(context);
    final ok = await run((c) => c.put(
          '/profiles/${widget.profileId}/app-group-limits/${widget.groupId}',
          {'limits': limits.map((x) => x.toJson()).toList()},
        ));
    if (ok) snack(l.limitsSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final board = ref.watch(appsBoardProvider(widget.profileId)).valueOrNull;
    final group = board?.groups.where((g) => g.id == widget.groupId).firstOrNull;
    if (board == null || group == null) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }
    final limitToday = group.limitOn(board.weekday);
    final members = board.appsIn(group.id);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Icon(Icons.timer_outlined, color: hueFor(group.id)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(groupLabel(l, group),
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'rename') await widget.onRename(group);
                  if (v == 'delete' && await widget.onDelete(group) && context.mounted) {
                    Navigator.pop(context);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'rename', child: Text(l.rename)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            ],
          ),
          Text(
            members.isEmpty
                ? l.appsEmptyGroup
                : members.map((a) => a.name).join(', '),
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(l.today, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(groupUsage(l, group, board.weekday)),
          if (group.adjustmentToday != 0)
            Text(
              l.timeAdjustment(
                  '${group.adjustmentToday > 0 ? '+' : '-'}${formatMinutes(group.adjustmentToday.abs())}'),
              style: TextStyle(
                  fontSize: 12,
                  color: group.adjustmentToday > 0 ? Colors.green : cs.error),
            ),
          if (limitToday != null && limitToday > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(l.extraToday),
                const Spacer(),
                OutlinedButton(
                  onPressed: () => setState(() => _extraPending -= 15),
                  child: const Text('−15m'),
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  onPressed: () => setState(() => _extraPending += 15),
                  child: const Text('+15m'),
                ),
              ],
            ),
            if (_extraPending != 0)
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      final v = await showAdjustTimeDialog(context, _extraPending);
                      if (v != null && mounted) setState(() => _extraPending = v);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(
                          '${_extraPending > 0 ? '+' : '-'}${formatMinutes(_extraPending.abs())}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _extraPending > 0 ? Colors.green : cs.error,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.edit_outlined, size: 14, color: cs.onSurfaceVariant),
                      ]),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() => _extraPending = 0),
                    child: Text(l.reset),
                  ),
                  FilledButton(
                    onPressed: _applying ? null : () => _applyExtra(board),
                    child: Text(l.apply),
                  ),
                ],
              ),
          ],
          const Divider(height: 32),
          Text(l.dailyLimits, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          DailyLimitsEditor(
            // rebuild from the server's values after a save
            key: ValueKey(group.limits.map((x) => '${x.dayOfWeek}:${x.allowedMinutes}').join(',')),
            initialLimits: group.limits,
            onSave: _saveLimits,
            collapsible: false,
            description: l.groupLimitsDesc,
          ),
        ],
      ),
    );
  }
}
