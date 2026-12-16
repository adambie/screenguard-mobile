import 'package:flutter/material.dart';

/// A card that starts folded, showing [title] and a one-line [summary], and
/// expands to [children]. Keeps the profile page short: rarely edited sections
/// stay out of the way of the frequent ones.
class CollapsibleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? summary;
  final List<Widget> children;
  final bool initiallyExpanded;

  const CollapsibleCard({
    super.key,
    required this.icon,
    required this.title,
    this.summary,
    required this.children,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // no divider lines above/below the expanded tile
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: summary == null
              ? null
              : Text(summary!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: children,
        ),
      ),
    );
  }
}
