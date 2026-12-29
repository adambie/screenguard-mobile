import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';
import '../auth_provider.dart';
import '../data_providers.dart';
import '../l10n.dart';
import '../widgets/error_view.dart';
import '../models.dart';
import '../utils.dart';
import 'main_shell.dart';
import 'profile_detail_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Future<void> _createProfile(String name) async {
    try {
      await ref.read(apiClientProvider).post('/profiles', {'display_name': name});
      ref.invalidate(dashboardProvider);
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (mounted) _showError(friendlyError(AppLocalizations.of(context), e));
    }
  }

  void _showCreateDialog() {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.newProfile),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l.profileNameLabel,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              Navigator.pop(ctx);
              _createProfile(v.trim());
            }
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                Navigator.pop(ctx);
                _createProfile(ctrl.text.trim());
              }
            },
            child: Text(l.create),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dashAsync = ref.watch(dashboardProvider);
    ref.listen(dashboardProvider, (_, state) {
      if (state.hasError && state.error is UnauthorizedException) {
        ref.read(authProvider.notifier).relogin();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('ScreenGuard'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) {
              if (v == 'signout') ref.read(authProvider.notifier).logout();
            },
            itemBuilder: (_) => [PopupMenuItem(value: 'signout', child: Text(l.signOut))],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider);
          ref.invalidate(appRequestsProvider);
          ref.invalidate(timeRequestsProvider);
        },
        child: dashAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.failedToLoad, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ErrorView(error: e, center: true, onRetry: () => ref.invalidate(dashboardProvider)),
              ],
            ),
          ),
          data: (data) {
            final (profiles, pendingAgents) = data;
            return CustomScrollView(
              slivers: [
                if (pendingAgents > 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: _PendingAgentsBanner(count: pendingAgents),
                    ),
                  ),
                const SliverToBoxAdapter(child: _TimeRequestsBanner()),
                const SliverToBoxAdapter(child: _AppRequestsBanner()),
                if (profiles.isEmpty)
                  SliverFillRemaining(child: Center(child: Text(l.noProfilesYet)))
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.separated(
                      itemCount: profiles.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) => _ProfileCard(profile: profiles[i]),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: Text(l.newProfile),
      ),
    );
  }
}

class _PendingAgentsBanner extends ConsumerWidget {
  final int count;
  const _PendingAgentsBanner({required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.tertiaryContainer,
      child: ListTile(
        leading: Icon(Icons.computer, color: cs.tertiary),
        title: Text(l.devicesWaiting(count), style: TextStyle(color: cs.onTertiaryContainer)),
        trailing: Icon(Icons.chevron_right, color: cs.tertiary),
        onTap: () {
          ref.invalidate(agentsProvider);
          ref.read(mainTabProvider.notifier).state = 1;
        },
      ),
    );
  }
}

/// Children's requests for more time (#23), answered as on the web dashboard:
/// add what was asked, give a pass for that long, or say no. Hidden when there
/// are none, and on servers without them (404).
class _TimeRequestsBanner extends ConsumerWidget {
  const _TimeRequestsBanner();

  Future<void> _decide(BuildContext context, WidgetRef ref, TimeRequest r, String action) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String msg;
    try {
      final done =
          await ref.read(apiClientProvider).post('/time-requests/${r.id}/decide', {
                'action': action,
                if (action != 'decline') 'minutes': r.minutes,
              })
              as Map<String, dynamic>?;
      final n = (done?['minutes'] as num?)?.toInt() ?? r.minutes;
      final until = done?['window_ends_at'] as String?;
      msg = switch (action) {
        'decline' => l.requestDeclined,
        'pass' => l.passGiven(n),
        _ => [l.requestAdded(n), if (until != null) l.allowedUntil(until)].join(' '),
      };
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
      return;
    } on ApiException catch (e) {
      msg = switch (e.code) {
        'not_waiting' => l.requestGone,
        'group_no_time' => l.requestGroupNoTime,
        _ => friendlyError(l, e),
      };
    } catch (e) {
      msg = friendlyError(l, e);
    }
    ref.invalidate(timeRequestsProvider);
    ref.invalidate(dashboardProvider);
    ref.invalidate(profileStatusProvider(r.profileId));
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final requests = ref.watch(timeRequestsProvider).valueOrNull ?? const [];
    if (requests.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card(
        color: cs.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.more_time, color: cs.primary),
                  const SizedBox(width: 8),
                  Text(
                    l.timeRequestsTitle,
                    style: TextStyle(fontWeight: FontWeight.w600, color: cs.onPrimaryContainer),
                  ),
                ],
              ),
              for (final r in requests) ...[
                const SizedBox(height: 8),
                Text(
                  timeRequestText(
                    l,
                    r.profileName,
                    r.minutes,
                    hasGroup: r.groupId != null,
                    groupBuiltin: r.groupBuiltin,
                    groupName: r.groupName,
                  ),
                  style: TextStyle(color: cs.onPrimaryContainer),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => _decide(context, ref, r, 'decline'),
                        child: Text(l.sayNo),
                      ),
                      OutlinedButton(
                        onPressed: () => _decide(context, ref, r, 'pass'),
                        child: Text(l.givePass),
                      ),
                      FilledButton(
                        onPressed: () => _decide(context, ref, r, 'extra'),
                        child: Text(l.addRequestedTime),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// New apps blocked on a child's computer, answered right here (as on the web
/// dashboard). Shown only while there are some; servers without apps send none.
class _AppRequestsBanner extends ConsumerWidget {
  const _AppRequestsBanner();

  Future<void> _decide(BuildContext context, WidgetRef ref, AppRequest r, bool approve) async {
    try {
      await ref.read(apiClientProvider).post('/profiles/${r.profileId}/app-approvals/decision', {
        'app_id': r.appId,
        'approve': approve,
      });
      ref.invalidate(appRequestsProvider);
      ref.invalidate(appsBoardProvider(r.profileId));
      ref.invalidate(appApprovalsProvider(r.profileId));
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyError(AppLocalizations.of(context), e))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final requests = ref.watch(appRequestsProvider).valueOrNull ?? const [];
    if (requests.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card(
        color: cs.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.new_releases_outlined, color: cs.tertiary),
                  const SizedBox(width: 8),
                  Text(
                    l.newAppsBlocked(requests.length),
                    style: TextStyle(fontWeight: FontWeight.w600, color: cs.onTertiaryContainer),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final r in requests)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.childTriedApp(r.profileName, r.name),
                        style: TextStyle(color: cs.onTertiaryContainer),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _decide(context, ref, r, false),
                      child: Text(l.keepBlocked),
                    ),
                    FilledButton(
                      onPressed: () => _decide(context, ref, r, true),
                      child: Text(l.allow),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final ProfileSummary profile;
  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final color = profileColor(profile.displayName);
    final isLocked = profile.enforce == 'lock';

    double? progress;
    if (profile.limitMinutes != null && profile.limitMinutes! > 0) {
      progress = (profile.usedMinutes / profile.limitMinutes!).clamp(0.0, 1.0);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileDetailScreen(profileId: profile.id)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 6, color: isLocked ? cs.error : color),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    radius: 24,
                    child: Text(
                      profile.displayName.isNotEmpty ? profile.displayName[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                profile.displayName,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (isLocked)
                              Chip(
                                label: Text(l.locked),
                                labelStyle: TextStyle(color: cs.onError, fontSize: 11),
                                backgroundColor: cs.error,
                                padding: EdgeInsets.zero,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _buildTimeText(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: cs.surfaceContainerHighest,
                  color: isLocked
                      ? cs.error
                      : progress > 0.9
                      ? Colors.orange
                      : color,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Icon(
                    profile.agentsOnline > 0 ? Icons.computer : Icons.computer_outlined,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l.devicesOnline(profile.agentsOnline, profile.agentsTotal),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeText(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    if (profile.limitMinutes == null) {
      return Text(l.usedNoLimit(formatMinutes(profile.usedMinutes)), style: style);
    }

    final remaining = profile.remainingMinutes ?? 0;
    return Text(
      l.usedWithLimit(
        formatMinutes(profile.usedMinutes),
        formatMinutes(remaining),
        formatMinutes(profile.limitMinutes!),
      ),
      style: style,
    );
  }
}
