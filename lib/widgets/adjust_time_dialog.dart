import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n.dart';

/// Exact time adjustment: add or remove hours and minutes. Opened by tapping the
/// pending value next to the ±15m buttons. Returns signed minutes, or null.
Future<int?> showAdjustTimeDialog(BuildContext context, int initialMinutes) {
  return showDialog<int>(
    context: context,
    builder: (_) => _AdjustTimeDialog(initialMinutes: initialMinutes),
  );
}

class _AdjustTimeDialog extends StatefulWidget {
  final int initialMinutes;
  const _AdjustTimeDialog({required this.initialMinutes});

  @override
  State<_AdjustTimeDialog> createState() => _AdjustTimeDialogState();
}

class _AdjustTimeDialogState extends State<_AdjustTimeDialog> {
  late bool _add = widget.initialMinutes >= 0;
  late final _hours =
      TextEditingController(text: '${widget.initialMinutes.abs() ~/ 60}');
  late final _minutes =
      TextEditingController(text: '${widget.initialMinutes.abs() % 60}');

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  int get _total {
    final h = int.tryParse(_hours.text) ?? 0;
    final m = int.tryParse(_minutes.text) ?? 0;
    final t = h * 60 + m;
    return _add ? t : -t;
  }

  Widget _field(TextEditingController c, String label, int max) => SizedBox(
        width: 88,
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(max > 99 ? 3 : 2),
          ],
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
          onTap: () =>
              c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.adjustTimeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                  value: true, label: Text(l.addTime), icon: const Icon(Icons.add)),
              ButtonSegment(
                  value: false,
                  label: Text(l.removeTime),
                  icon: const Icon(Icons.remove)),
            ],
            selected: {_add},
            onSelectionChanged: (s) => setState(() => _add = s.first),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _field(_hours, l.hoursShort, 23),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(':', style: TextStyle(fontSize: 20)),
              ),
              _field(_minutes, l.minutesShort, 59),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _total),
          child: Text(l.confirm),
        ),
      ],
    );
  }
}
