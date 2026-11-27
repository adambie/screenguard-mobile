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
import '../widgets/apps_card.dart';
import '../widgets/collapsible_card.dart';
import '../widgets/daily_limits_editor.dart';
import '../widgets/schedule_editor.dart';
import '../widgets/sites_board.dart';
import '../widgets/usage_chart.dart';

class ProfileDetailScreen extends ConsumerStatefulWidget {
  final String profileId;
  const ProfileDetailScreen({super.key, required this.profileId});

  @override
  ConsumerState<ProfileDetailScreen> createState() =>
      _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends ConsumerState<ProfileDetailScreen> {
  int _adjustPending = 0;
  bool _applyingAdj = false;
  bool _locking = false;
  bool _unlocking = false;

  @override
  void dispose() {
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(profileStatusProvider(widget.profileId));
    ref.invalidate(profileDetailProvider(widget.profileId));
    ref.invalidate(blockedDomainsProvider(widget.profileId));
    ref.invalidate(appsBoardProvider(widget.profileId));
    ref.invalidate(appApprovalsProvider(widget.profileId));
    ref.invalidate(dashboardProvider);
  }

  Future<void> _editAdjustment() async {
    final v = await showAdjustTimeDialog(context, _adjustPending);
    if (v != null && mounted) setState(() => _adjustPending = v);
  }

  Future<void> _applyAdjustment() async {
    if (_adjustPending == 0) return;
    setState(() => _applyingAdj = true);
    try {
      final now = DateTime.now();
      final dateStr = ref
              .read(profileStatusProvider(widget.profileId))
              .valueOrNull
              ?.today
              .date ??
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      await ref.read(apiClientProvider).post(
        '/profiles/${widget.profileId}/adjustments',
        {'target_date': dateStr, 'adjustment_minutes': _adjustPending, 'reason': null},
      );
      setState(() => _adjustPending = 0);
      _refresh();
      if (mounted) _snack(AppLocalizations.of(context).timeAdjusted);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) {
        _refresh();
        _snack(friendlyError(AppLocalizations.of(context), e), error: true);
      }
    } finally {
      if (mounted) setState(() => _applyingAdj = false);
    }
  }

  Future<void> _lockNow() async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(l.lockNowConfirmTitle, l.lockNowConfirmBody);
    if (!ok) return;
    setState(() => _locking = true);
    try {
      await ref
          .read(apiClientProvider)
          .post('/profiles/${widget.profileId}/lock-now');
      _refresh();
      if (mounted) _snack(AppLocalizations.of(context).screenTimeLocked);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    } finally {
      if (mounted) setState(() => _locking = false);
    }
  }

  /// Parent lock (#28): locks without touching the child's time.
  Future<void> _parentLock() async {
    final l = AppLocalizations.of(context);
    final mode = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.nights_stay_outlined),
              title: Text(l.lockToday),
              subtitle: Text(l.lockTodayDesc),
              onTap: () => Navigator.pop(ctx, 'today'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outlined),
              title: Text(l.lockUntilUnlocked),
              subtitle: Text(l.lockUntilUnlockedDesc),
              onTap: () => Navigator.pop(ctx, 'until_unlocked'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(l.lockKeepsTime,
                  style: TextStyle(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      fontSize: 12)),
            ),
          ],
        ),
      ),
    );
    if (mode == null) return;
    setState(() => _locking = true);
    try {
      await ref
          .read(apiClientProvider)
          .post('/profiles/${widget.profileId}/lock', {'mode': mode});
      _refresh();
      if (mounted) _snack(l.screenTimeLocked);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    } finally {
      if (mounted) setState(() => _locking = false);
    }
  }

  Future<void> _parentUnlock() async {
    final l = AppLocalizations.of(context);
    setState(() => _unlocking = true);
    try {
      await ref
          .read(apiClientProvider)
          .post('/profiles/${widget.profileId}/unlock');
      _refresh();
      if (mounted) _snack(l.screenTimeUnlocked);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    } finally {
      if (mounted) setState(() => _unlocking = false);
    }
  }

  Future<void> _unlock(TodayStatus today) async {
    final minutes = unlockAdjustmentFor(today.adjustmentsMinutes);
    if (minutes == 0) return;
    final l = AppLocalizations.of(context);
    final ok = await _confirm(l.unlockConfirmTitle, l.unlockConfirmBody);
    if (!ok) return;
    setState(() => _unlocking = true);
    try {
      await ref.read(apiClientProvider).post(
        '/profiles/${widget.profileId}/adjustments',
        {
          'target_date': today.date,
          'adjustment_minutes': minutes,
          'reason': 'unlock',
        },
      );
      _refresh();
      if (mounted) _snack(AppLocalizations.of(context).screenTimeUnlocked);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    } finally {
      if (mounted) setState(() => _unlocking = false);
    }
  }

  Future<void> _sendMessage(String body) async {
    try {
      await ref
          .read(apiClientProvider)
          .post('/profiles/${widget.profileId}/notify', {'body': body});
      if (mounted) _snack(AppLocalizations.of(context).messageSent);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _saveLimits(List<DailyLimit> limits) async {
    try {
      await ref.read(apiClientProvider).put(
        '/profiles/${widget.profileId}/daily-limits',
        {'limits': limits.map((l) => l.toJson()).toList()},
      );
      _refresh();
      if (mounted) _snack(AppLocalizations.of(context).limitsSaved);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _saveSchedules(List<Schedule> schedules) async {
    try {
      await ref.read(apiClientProvider).put(
        '/profiles/${widget.profileId}/schedules',
        {'schedules': schedules.map((s) => s.toJson()).toList()},
      );
      _refresh();
      if (mounted) _snack(AppLocalizations.of(context).scheduleSaved);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _saveLanguage(String lang) async {
    try {
      await ref.read(apiClientProvider).patch(
        '/profiles/${widget.profileId}',
        {'language': lang},
      );
      ref.invalidate(profileDetailProvider(widget.profileId));
      if (mounted) _snack(AppLocalizations.of(context).languageSaved);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _savePreserveTasksOnLock(bool preserve) async {
    try {
      await ref.read(apiClientProvider).patch(
        '/profiles/${widget.profileId}',
        {'preserve_tasks_on_lock': preserve},
      );
      ref.invalidate(profileDetailProvider(widget.profileId));
      if (mounted) _snack(AppLocalizations.of(context).lockBehaviorSaved);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _saveGraceMinutes(int minutes) async {
    try {
      await ref.read(apiClientProvider).patch(
        '/profiles/${widget.profileId}',
        {'lockout_grace_minutes': minutes},
      );
      ref.invalidate(profileDetailProvider(widget.profileId));
      if (mounted) _snack(AppLocalizations.of(context).graceMinutesSaved);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _rename(String newName) async {
    try {
      await ref.read(apiClientProvider).patch(
        '/profiles/${widget.profileId}',
        {'display_name': newName},
      );
      _refresh();
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(l.deleteProfileTitle, l.deleteProfileBody);
    if (!ok) return;
    try {
      await ref.read(apiClientProvider).delete('/profiles/${widget.profileId}');
      if (mounted) {
        ref.invalidate(dashboardProvider);
        Navigator.pop(context);
      }
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _snack(friendlyError(AppLocalizations.of(context), e), error: true);
    }
  }




  void _showRenameDialog(String currentName) {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.renameProfile),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(ctx);
                _rename(name);
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }

  void _showMessageDialog() {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.sendMessage),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l.messageToUser,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final msg = ctrl.text.trim();
              if (msg.isNotEmpty) {
                Navigator.pop(ctx);
                _sendMessage(msg);
              }
            },
            child: Text(l.send),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(String title, String body) async {
    final l = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final detailAsync = ref.watch(profileDetailProvider(widget.profileId));
    final statusAsync = ref.watch(profileStatusProvider(widget.profileId));
    ref.listen(profileDetailProvider(widget.profileId), (_, state) {
      if (state.hasError && state.error is UnauthorizedException) {
        ref.read(authProvider.notifier).relogin();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: detailAsync.when(
          data: (p) => Text(p.displayName),
          loading: () => Text(l.profileTitle),
          error: (err, st) => Text(l.profileTitle),
        ),
        actions: [
          detailAsync.when(
            data: (p) => PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'rename') _showRenameDialog(p.displayName);
                if (v == 'delete') _delete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'rename', child: Text(l.rename)),
                PopupMenuItem(value: 'delete', child: Text(l.delete)),
              ],
            ),
            loading: () => const SizedBox(),
            error: (err, st) => const SizedBox(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(context, statusAsync),
              const SizedBox(height: 16),
              UsageChart(profileId: widget.profileId),
              const SizedBox(height: 16),
              detailAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ErrorView(error: e),
                  ),
                ),
                data: (profile) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DailyLimitsEditor(
                      initialLimits: profile.dailyLimits,
                      onSave: _saveLimits,
                    ),
                    const SizedBox(height: 16),
                    ScheduleEditor(
                      initialSchedules: profile.schedules,
                      onSave: _saveSchedules,
                    ),
                    const SizedBox(height: 16),
                    AppsCard(
                      profileId: widget.profileId,
                      profileName: profile.displayName,
                    ),
                    SitesCard(
                      profileId: widget.profileId,
                      profileName: profile.displayName,
                    ),
                    _buildMoreSettings(context, profile),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, AsyncValue<ProfileStatus> statusAsync) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: statusAsync.when(
          loading: () => const Center(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e),
          data: (status) {
            final today = status.today;
            final isLocked = today.enforce == 'lock';
            final hasLimit = today.limitMinutes != null;
            final canUnlock = unlockAdjustmentFor(today.adjustmentsMinutes) > 0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.today, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLocked
                                ? l.locked
                                : hasLimit
                                    ? formatMinutes(today.remainingMinutes)
                                    : l.noLimit,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: isLocked
                                      ? cs.error
                                      : today.remainingMinutes < 15 && hasLimit
                                          ? Colors.orange
                                          : cs.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasLimit
                                ? l.usedOfLimit(
                                    formatMinutes(today.usedMinutes),
                                    formatMinutes(today.limitMinutes!),
                                  )
                                : l.usedOf(formatMinutes(today.usedMinutes)),
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          if (today.adjustmentsMinutes != 0)
                            Text(
                              l.timeAdjustment(
                                '${today.adjustmentsMinutes > 0 ? '+' : ''}${formatMinutes(today.adjustmentsMinutes.abs())}',
                              ),
                              style: TextStyle(
                                color: today.adjustmentsMinutes > 0
                                    ? Colors.green
                                    : cs.error,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        // Once a ±15m is pending, tapping the value edits it exactly.
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: _adjustPending == 0 ? null : _editAdjustment,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _adjustPending == 0
                                      ? l.adjust
                                      : '${_adjustPending > 0 ? '+' : '-'}${formatMinutes(_adjustPending.abs())}',
                                  style: TextStyle(
                                    color: _adjustPending > 0
                                        ? Colors.green
                                        : _adjustPending < 0
                                            ? cs.error
                                            : cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (_adjustPending != 0) ...[
                                  const SizedBox(width: 4),
                                  Icon(Icons.edit_outlined,
                                      size: 14, color: cs.onSurfaceVariant),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _AdjBtn(
                              label: '−15m',
                              onTap: () => setState(() => _adjustPending -= 15),
                            ),
                            const SizedBox(width: 4),
                            _AdjBtn(
                              label: '+15m',
                              onTap: () => setState(() => _adjustPending += 15),
                            ),
                          ],
                        ),
                        if (_adjustPending != 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => setState(() => _adjustPending = 0),
                                style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8)),
                                child: Text(l.reset),
                              ),
                              FilledButton(
                                onPressed: _applyingAdj ? null : _applyAdjustment,
                                style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8)),
                                child: _applyingAdj
                                    ? const SizedBox(
                                        height: 14,
                                        width: 14,
                                        child: CircularProgressIndicator(strokeWidth: 2))
                                    : Text(l.apply),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (today.parentLockSupported)
                  _buildParentLockRow(context, today, canUnlock)
                else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _locking ? null : _lockNow,
                        icon: _locking
                            ? const SizedBox(
                                height: 14,
                                width: 14,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.lock_outlined),
                        label: Text(l.lockNow),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cs.error,
                          side: BorderSide(color: cs.error),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: canUnlock && !_unlocking
                            ? () => _unlock(today)
                            : null,
                        icon: _unlocking
                            ? const SizedBox(
                                height: 14,
                                width: 14,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.lock_open_outlined),
                        label: Text(l.unlock),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green,
                          disabledForegroundColor: cs.onSurfaceVariant,
                          side: BorderSide(
                            color: canUnlock ? Colors.green : cs.outlineVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _showMessageDialog,
                    icon: const Icon(Icons.message_outlined),
                    label: Text(l.message),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _spinner() => const SizedBox(
      height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2));

  /// Lock / Unlock with the parent lock; "Restore time" stays for deductions
  /// (or a lock made by an older app via /lock-now).
  Widget _buildParentLockRow(
      BuildContext context, TodayStatus today, bool canRestore) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final green = OutlinedButton.styleFrom(
      foregroundColor: Colors.green,
      side: const BorderSide(color: Colors.green),
    );
    if (today.parentLocked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.lock, size: 16, color: cs.error),
            const SizedBox(width: 6),
            Text(
              today.parentLockUntil != null
                  ? l.lockedUntilMidnight
                  : l.lockedUntilUnlocked,
              style: TextStyle(color: cs.error, fontWeight: FontWeight.w600),
            ),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _unlocking ? null : _parentUnlock,
              icon: _unlocking ? _spinner() : const Icon(Icons.lock_open_outlined),
              label: Text(l.unlock),
              style: green,
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _locking ? null : _parentLock,
            icon: _locking ? _spinner() : const Icon(Icons.lock_outlined),
            label: Text(l.lock),
            style: OutlinedButton.styleFrom(
              foregroundColor: cs.error,
              side: BorderSide(color: cs.error),
            ),
          ),
        ),
        if (canRestore) ...[
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _unlocking ? null : () => _unlock(today),
              icon: _unlocking ? _spinner() : const Icon(Icons.restore),
              label: Text(l.restoreTime),
              style: green,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMoreSettings(BuildContext context, Profile profile) {
    final l = AppLocalizations.of(context);
    final divider =
        Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);
    return CollapsibleCard(
      icon: Icons.tune,
      title: l.moreSettings,
      summary: l.moreSettingsDesc,
      children: [
        // the sections are Cards elsewhere; flat here, split by dividers
        Theme(
          data: Theme.of(context).copyWith(
            cardTheme: const CardThemeData(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: Colors.transparent,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLockBehaviorCard(context, profile),
              divider,
              _buildLanguageCard(context, profile),
              divider,
              _buildLinkedUsersCard(context, profile),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageCard(BuildContext context, Profile profile) {
    final l = AppLocalizations.of(context);
    const langs = {
      'en': 'English',
      'es': 'Español',
      'fr': 'Français',
      'de': 'Deutsch',
      'pt': 'Português',
      'pl': 'Polski',
      'hu': 'Magyar',
    };
    String selected = profile.language;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.notifLanguage, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            StatefulBuilder(builder: (ctx, setState) {
              return Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selected,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: langs.entries
                          .map((e) => DropdownMenuItem(
                              value: e.key, child: Text(e.value)))
                          .toList(),
                      onChanged: (v) => setState(() => selected = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _saveLanguage(selected),
                    child: Text(l.save),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLockBehaviorCard(BuildContext context, Profile profile) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(l.keepTasksRunning),
              subtitle: Text(l.keepTasksRunningHint),
              value: profile.preserveTasksOnLock,
              onChanged: _savePreserveTasksOnLock,
            ),
            if (!profile.preserveTasksOnLock) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.graceMinutesLabel,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    _GraceEditor(
                      initialValue: profile.lockoutGraceMinutes,
                      onSave: _saveGraceMinutes,
                    ),
                    const SizedBox(height: 6),
                    Text(l.graceMinutesHint,
                        style: TextStyle(
                            fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLinkedUsersCard(BuildContext context, Profile profile) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    if (profile.agentUsers.isEmpty) return const SizedBox();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.linkedAccounts, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...profile.agentUsers.map((u) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: cs.secondaryContainer,
                    child: Icon(Icons.person, color: cs.onSecondaryContainer),
                  ),
                  title: Text(u.localUsername),
                  subtitle: Text('UID ${u.localUid}'),
                  trailing: Chip(
                    label: Text(u.status),
                    labelStyle: TextStyle(fontSize: 11, color: cs.onPrimaryContainer),
                    backgroundColor: cs.primaryContainer,
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _GraceEditor extends StatefulWidget {
  final int initialValue;
  final ValueChanged<int> onSave;
  const _GraceEditor({required this.initialValue, required this.onSave});

  @override
  State<_GraceEditor> createState() => _GraceEditorState();
}

class _GraceEditorState extends State<_GraceEditor> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              suffixText: 'min',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _submit,
          child: Text(l.save),
        ),
      ],
    );
  }

  void _submit() {
    final v = int.tryParse(_ctrl.text) ?? widget.initialValue;
    widget.onSave(v.clamp(0, 60));
  }
}

class _AdjBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AdjBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
