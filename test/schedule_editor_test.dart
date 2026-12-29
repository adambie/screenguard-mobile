import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/l10n.dart';
import 'package:screenguard/models.dart';
import 'package:screenguard/widgets/schedule_editor.dart';

Future<void> pumpEditor(WidgetTester tester, List<Schedule> windows,
    Future<void> Function(List<Schedule>) onSave) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: const [AppLocalizations.delegate],
    home: Scaffold(
      body: SingleChildScrollView(
        child: ScheduleEditor(initialSchedules: windows, onSave: onSave),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Allowed time windows')); // the card starts collapsed
  await tester.pumpAndSettle();
}

FilledButton saveButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

void main() {
  final l = AppLocalizations(const Locale('en'));

  testWidgets('a window ending at 00:00 can not be saved', (tester) async {
    await pumpEditor(tester,
        const [Schedule(dayOfWeek: 0, startTime: '08:00', endTime: '00:00')], (_) async {});
    await tester.tap(find.byTooltip(l.editWindow));
    await tester.pumpAndSettle();
    expect(find.text(l.windowEndBeforeStart), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a normal window can be saved', (tester) async {
    await pumpEditor(tester,
        const [Schedule(dayOfWeek: 0, startTime: '08:00', endTime: '20:00')], (_) async {});
    await tester.tap(find.byTooltip(l.editWindow));
    await tester.pumpAndSettle();
    expect(find.text(l.windowEndBeforeStart), findsNothing);
    expect(saveButton(tester).onPressed, isNotNull);
  });
}
