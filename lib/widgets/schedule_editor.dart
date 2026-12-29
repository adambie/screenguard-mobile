import 'package:flutter/material.dart';
import '../l10n.dart';
import '../utils.dart';
import 'collapsible_card.dart';
import '../models.dart';

class ScheduleEditor extends StatefulWidget {
  final List<Schedule> initialSchedules;
  final Future<void> Function(List<Schedule>) onSave;

  const ScheduleEditor({
    super.key,
    required this.initialSchedules,
    required this.onSave,
  });

  @override
  State<ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<ScheduleEditor> {
  late List<Schedule> _schedules;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _schedules = List.from(widget.initialSchedules);
  }

  void _delete(int index) => setState(() => _schedules.removeAt(index));

  /// Adds [added] (one window per chosen day), replacing the window at
  /// [replacing] if editing. Identical windows on the same day are kept once.
  void _merge(List<Schedule> added, {int? replacing}) {
    setState(() {
      if (replacing != null) _schedules.removeAt(replacing);
      for (final s in added) {
        final dup = _schedules.any((x) =>
            x.dayOfWeek == s.dayOfWeek &&
            x.startTime == s.startTime &&
            x.endTime == s.endTime);
        if (!dup) _schedules.add(s);
      }
      _schedules.sort((a, b) => a.dayOfWeek != b.dayOfWeek
          ? a.dayOfWeek.compareTo(b.dayOfWeek)
          : a.startTime.compareTo(b.startTime));
    });
  }

  Future<void> _addNew() async {
    final result = await _showScheduleDialog(context, null);
    if (result != null) _merge(result);
  }

  Future<void> _edit(int index) async {
    final result = await _showScheduleDialog(context, _schedules[index]);
    if (result != null) _merge(result, replacing: index);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSave(_schedules);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final perDay = List<String?>.generate(7, (d) {
      final w = _schedules.where((s) => s.dayOfWeek == d).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));
      return w.isEmpty
          ? null
          : w.map((s) => '${s.startTime}–${s.endTime}').join(', ');
    });
    final summary = summarizeWeek(perDay, l.dayShort);
    return CollapsibleCard(
      icon: Icons.schedule,
      title: l.timeWindows,
      summary: summary.isEmpty ? l.noWindows : summary,
      children: [
        Text(
          l.timeWindowsDesc,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        if (_schedules.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l.noWindows,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(_schedules.length, (i) {
            final s = _schedules[i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Chip(label: Text(l.dayShort(s.dayOfWeek))),
              title: Text('${s.startTime} – ${s.endTime}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: l.editWindow,
                    onPressed: () => _edit(i),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: cs.error),
                    tooltip: l.deleteWindow,
                    onPressed: () => _delete(i),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _addNew,
          icon: const Icon(Icons.add),
          label: Text(l.addWindow),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.saveWindows),
          ),
        ),
      ],
    );
  }
}

/// Add or edit a window. Several days can be chosen at once (with Mon–Fri,
/// Sat–Sun and Every day shortcuts); returns one window per chosen day.
Future<List<Schedule>?> _showScheduleDialog(
  BuildContext context,
  Schedule? existing,
) async {
  final days = <int>{existing?.dayOfWeek ?? 0};
  TimeOfDay startTime = existing != null
      ? stringToTimeOfDay(existing.startTime)
      : const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay endTime = existing != null
      ? stringToTimeOfDay(existing.endTime)
      : const TimeOfDay(hour: 20, minute: 0);

  return showDialog<List<Schedule>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialog) {
        final l = AppLocalizations.of(ctx);
        // A window can't cross midnight: an end at or before the start
        // (00:00 included) would leave the whole day outside the window.
        final validTimes = endTime.hour * 60 + endTime.minute >
            startTime.hour * 60 + startTime.minute;
        return AlertDialog(
          title: Text(existing == null ? l.addTimeWindow : l.editTimeWindow),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(l.daysLabel,
                    style: Theme.of(ctx).textTheme.bodySmall),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (label, set) in [
                    ('${l.dayShort(0)}–${l.dayShort(4)}', {0, 1, 2, 3, 4}),
                    ('${l.dayShort(5)}–${l.dayShort(6)}', {5, 6}),
                    (l.everyDay, {0, 1, 2, 3, 4, 5, 6}),
                  ])
                    ActionChip(
                      label: Text(label),
                      onPressed: () => setStateDialog(() => days
                        ..clear()
                        ..addAll(set)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (var d = 0; d < 7; d++)
                    FilterChip(
                      label: Text(l.dayShort(d)),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      selected: days.contains(d),
                      onSelected: (on) => setStateDialog(
                          () => on ? days.add(d) : days.remove(d)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _TimeTile(
                      label: l.start,
                      time: startTime,
                      onTap: () async {
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: startTime,
                          builder: (context, child) => MediaQuery(
                            data: MediaQuery.of(
                              context,
                            ).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          ),
                        );
                        if (t != null) setStateDialog(() => startTime = t);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimeTile(
                      label: l.end,
                      time: endTime,
                      onTap: () async {
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: endTime,
                          builder: (context, child) => MediaQuery(
                            data: MediaQuery.of(
                              context,
                            ).copyWith(alwaysUse24HourFormat: true),
                            child: child!,
                          ),
                        );
                        if (t != null) setStateDialog(() => endTime = t);
                      },
                    ),
                  ),
                ],
              ),
              if (!validTimes) ...[
                const SizedBox(height: 12),
                Text(l.windowEndBeforeStart,
                    style: TextStyle(
                        color: Theme.of(ctx).colorScheme.error, fontSize: 13)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: days.isEmpty || !validTimes
                  ? null
                  : () => Navigator.pop(ctx, [
                        for (final d in days.toList()..sort())
                          Schedule(
                            // the edited window keeps its id on its own day
                            id: d == existing?.dayOfWeek ? existing?.id : null,
                            dayOfWeek: d,
                            startTime: timeOfDayToString(startTime),
                            endTime: timeOfDayToString(endTime),
                          ),
                      ]),
              child: Text(l.save),
            ),
          ],
        );
      },
    ),
  );
}

class _TimeTile extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              timeOfDayToString(time),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
