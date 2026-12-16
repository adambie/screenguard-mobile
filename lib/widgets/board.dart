import 'package:flutter/material.dart';

/// Stable colour for a name, so the same app or site always looks the same.
Color hueFor(String s) {
  var h = 0;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return HSLColor.fromAHSL(1, (h % 360).toDouble(), 0.55, 0.45).toColor();
}

/// One app or site on a board. Tap opens its actions; long-press drags it to
/// another box (both work, tap is the main way on a phone).
class BoardTile<T extends Object> extends StatelessWidget {
  final T data;
  final String label;
  final String? subtitle;
  /// Small highlighted badge, e.g. "new".
  final String? badge;
  final VoidCallback onTap;

  const BoardTile({
    super.key,
    required this.data,
    required this.label,
    this.subtitle,
    this.badge,
    required this.onTap,
  });

  Widget _chip(BuildContext context, {bool dragging = false}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
      decoration: BoxDecoration(
        color: dragging ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: badge != null ? Border.all(color: cs.tertiary, width: 1.5) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: hueFor(label),
            child: Text(
              label.isEmpty ? '?' : label.characters.first.toUpperCase(),
              style: const TextStyle(
                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: cs.tertiary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(badge!,
                  style: TextStyle(
                      fontSize: 10, color: cs.onTertiary, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<T>(
      data: data,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(20),
        child: _chip(context, dragging: true),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _chip(context)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: _chip(context),
      ),
    );
  }
}

/// A box of tiles that accepts dropped tiles. [accent] marks its meaning
/// (red = blocked, green = allowed, other = a group).
class BoardBox<T extends Object> extends StatelessWidget {
  final Color accent;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> tiles;
  final String emptyText;
  final void Function(T data) onDrop;
  final bool Function(T data)? canAccept;
  /// Tapping the header (e.g. a group's limits); shows a chevron when set.
  final VoidCallback? onHeaderTap;
  final Widget? trailing;

  const BoardBox({
    super.key,
    required this.accent,
    required this.title,
    this.subtitle,
    this.icon,
    required this.tiles,
    required this.emptyText,
    required this.onDrop,
    this.canAccept,
    this.onHeaderTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DragTarget<T>(
      onWillAcceptWithDetails: (d) => canAccept?.call(d.data) ?? true,
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: hovering ? accent.withValues(alpha: 0.12) : accent.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accent.withValues(alpha: hovering ? 0.9 : 0.35),
              width: hovering ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                onTap: onHeaderTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
                  child: Row(
                    children: [
                      if (icon != null)
                        Icon(icon, size: 18, color: accent)
                      else
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                            if (subtitle != null)
                              Text(subtitle!,
                                  style: TextStyle(
                                      fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      ?trailing,
                      if (onHeaderTap != null)
                        Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
                child: tiles.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                        child: Text(emptyText,
                            style: TextStyle(
                                fontSize: 12.5, color: cs.onSurfaceVariant)),
                      )
                    : Wrap(spacing: 6, runSpacing: 6, children: tiles),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom sheet of actions for one tile: a title and a list of choices.
Future<V?> showTileActions<V>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<(IconData, String, V)> actions,
  String? sectionLabel,
}) {
  return showModalBottomSheet<V>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(title,
                  style: Theme.of(ctx).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              subtitle: subtitle == null ? null : Text(subtitle),
            ),
            if (sectionLabel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(sectionLabel,
                    style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
              ),
            for (final (icon, label, value) in actions)
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.pop(ctx, value),
              ),
          ],
        ),
      ),
    ),
  );
}
