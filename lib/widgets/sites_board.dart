import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';
import '../auth_provider.dart';
import '../data_providers.dart';
import '../l10n.dart';
import '../models.dart';
import '../utils.dart';
import 'board.dart';

/// Web pages of one child: Blocked and Allowed boxes, like the web UI's board.
/// "Allowed" sites stay on the list without being blocked (`enabled` = false),
/// so a parent can switch them back quickly.
class SitesBoard extends ConsumerStatefulWidget {
  final String profileId;
  const SitesBoard({super.key, required this.profileId});

  /// Its own screen, opened from [SitesCard].
  static Route<void> route(String profileId, String profileName) =>
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).webPagesOf(profileName)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: SitesBoard(profileId: profileId),
          ),
        ),
      );

  @override
  ConsumerState<SitesBoard> createState() => _SitesBoardState();
}

class _SitesBoardState extends ConsumerState<SitesBoard> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  String get _base => '/profiles/${widget.profileId}/blocked-domains';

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
    _ctrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {bool error = false, SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          action: action,
          // with an Undo action Flutter keeps it until dismissed; let it time out
          persist: false,
          backgroundColor: error ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  Future<bool> _call(Future<void> Function(ApiClient c) f) async {
    try {
      await f(ref.read(apiClientProvider));
      ref.invalidate(blockedDomainsProvider(widget.profileId));
      return true;
    } on UnauthorizedException {
      ref.read(authProvider.notifier).relogin();
    } on ApiException catch (e) {
      if (mounted) _snack(e.message, error: true);
    } catch (e) {
      if (mounted) _snack(AppLocalizations.of(context).boardError, error: true);
    }
    return false;
  }

  /// Adds a typed site to Blocked; one already listed just moves there (the
  /// server has no upsert, and a second insert of the same domain fails).
  Future<void> _add(List<BlockedDomain> current) async {
    final l = AppLocalizations.of(context);
    final domain = cleanDomain(_ctrl.text);
    if (domain == null) {
      if (_ctrl.text.trim().isNotEmpty) _snack(l.siteInvalid, error: true);
      return;
    }
    setState(() => _busy = true);
    final existing = current.where((d) => d.domain == domain).firstOrNull;
    final ok = await _call(
      (c) => existing != null
          ? c.patch('$_base/${existing.id}', {'enabled': true})
          : c.post(_base, {'domain': domain, 'enabled': true}),
    );
    if (mounted) setState(() => _busy = false);
    if (ok) _ctrl.clear();
  }

  Future<void> _set(BlockedDomain d, bool blocked) async {
    final l = AppLocalizations.of(context);
    final ok = await _call(
      (c) => c.patch('$_base/${d.id}', {'enabled': blocked}),
    );
    if (ok && mounted) {
      _snack(
        l.boardMoved(d.domain, blocked ? l.blocked : l.allowed),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => _set(d, !blocked),
        ),
      );
    }
  }

  Future<void> _remove(BlockedDomain d) async {
    final l = AppLocalizations.of(context);
    final ok = await _call((c) => c.delete('$_base/${d.id}'));
    if (ok && mounted) {
      _snack(
        l.siteRemoved(d.domain),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => _call(
            (c) => c.post(_base, {'domain': d.domain, 'enabled': d.enabled}),
          ),
        ),
      );
    }
  }

  Future<void> _actions(BlockedDomain d) async {
    final l = AppLocalizations.of(context);
    final v = await showTileActions<String>(
      context,
      title: d.domain,
      actions: [
        if (d.enabled)
          (Icons.check_circle_outline, l.allow, 'allow')
        else
          (Icons.block, l.block, 'block'),
        (Icons.delete_outline, l.siteRemove, 'remove'),
      ],
    );
    if (v == 'allow') await _set(d, false);
    if (v == 'block') await _set(d, true);
    if (v == 'remove') await _remove(d);
  }

  Widget _tile(BlockedDomain d) => BoardTile<BlockedDomain>(
    data: d,
    label: d.domain,
    onTap: () => _actions(d),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final domainsAsync = ref.watch(blockedDomainsProvider(widget.profileId));
    final current = domainsAsync.valueOrNull ?? const <BlockedDomain>[];
    final blocked = current.where((d) => d.enabled).toList()
      ..sort((a, b) => a.domain.compareTo(b.domain));
    final allowed = current.where((d) => !d.enabled).toList()
      ..sort((a, b) => a.domain.compareTo(b.domain));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.sitesHint,
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: l.domainHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(current),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _busy ? null : () => _add(current),
              icon: _busy
                  ? const SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.block, size: 18),
              label: Text(l.block),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (domainsAsync.isLoading && !domainsAsync.hasValue)
          const Center(child: CircularProgressIndicator())
        else if (domainsAsync.hasError)
          Text('${domainsAsync.error}')
        else ...[
          BoardBox<BlockedDomain>(
            accent: cs.error,
            icon: Icons.block,
            title: l.blocked,
            subtitle: l.sitesBlockedHint,
            tiles: blocked.map(_tile).toList(),
            emptyText: l.sitesEmptyBlocked,
            canAccept: (d) => !d.enabled,
            onDrop: (d) => _set(d, true),
          ),
          const SizedBox(height: 10),
          BoardBox<BlockedDomain>(
            accent: Colors.green,
            icon: Icons.check_circle_outline,
            title: l.allowed,
            subtitle: l.sitesAllowedHint,
            tiles: allowed.map(_tile).toList(),
            emptyText: l.sitesEmptyAllowed,
            canAccept: (d) => d.enabled,
            onDrop: (d) => _set(d, false),
          ),
        ],
      ],
    );
  }
}

/// One-line entry on the profile page, like the Apps card.
class SitesCard extends ConsumerWidget {
  final String profileId;
  final String profileName;
  const SitesCard({
    super.key,
    required this.profileId,
    required this.profileName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final sites =
        ref.watch(blockedDomainsProvider(profileId)).valueOrNull ?? const [];
    final blocked = sites.where((d) => d.enabled).length;
    final allowed = sites.length - blocked;
    final summary = sites.isEmpty
        ? l.sitesEmptyBlocked
        : [
            l.sitesBlockedCount(blocked),
            if (allowed > 0) l.sitesAllowedCount(allowed),
          ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: const Icon(Icons.public),
          title: Text(
            l.webPages,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            summary,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          onTap: () =>
              Navigator.push(context, SitesBoard.route(profileId, profileName)),
        ),
      ),
    );
  }
}
