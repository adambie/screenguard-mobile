import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data_providers.dart';
import '../l10n.dart';
import '../screens/apps_screen.dart';

/// Compact entry to a child's apps on the profile page: counts, "new" requests
/// and whether new apps are blocked. Hidden on servers without apps (#27).
class AppsCard extends ConsumerWidget {
  final String profileId;
  final String profileName;
  const AppsCard({super.key, required this.profileId, required this.profileName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final board = ref.watch(appsBoardProvider(profileId)).valueOrNull;
    final approvals = ref.watch(appApprovalsProvider(profileId)).valueOrNull;
    if (board == null) return const SizedBox.shrink();

    final blockedId = board.blockedGroup?.id;
    final blocked = blockedId == null ? 0 : board.appsIn(blockedId).length;
    final limited = board.apps.where((a) => a.groupId != null && a.groupId != blockedId).length;
    final newCount = approvals?.pending.length ?? 0;
    final parts = [
      l.appsCount(board.apps.length),
      if (blocked > 0) l.appsBlockedCount(blocked),
      if (limited > 0) l.appsLimitedCount(limited),
      if (approvals?.enabled == true) l.newAppsAreBlocked,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: const Icon(Icons.apps),
          title: Text(l.apps, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(parts.join(' · '),
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: cs.tertiary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(l.newCount(newCount),
                      style: TextStyle(
                          color: cs.onTertiary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AppsScreen(profileId: profileId, profileName: profileName),
            ),
          ),
        ),
      ),
    );
  }
}
