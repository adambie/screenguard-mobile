import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/l10n.dart';
import 'package:screenguard/widgets/adjust_time_dialog.dart';

/// Opens the dialog with [initial], lets [act] interact, taps Confirm and
/// returns what the dialog popped.
Future<int?> run(WidgetTester tester, int initial,
    Future<void> Function() act) async {
  int? result;
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: const [AppLocalizations.delegate],
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => result = await showAdjustTimeDialog(context, initial),
        child: const Text('open'),
      ),
    ),
  ));
  await tester.pumpAndSettle(); // localizations load asynchronously
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await act();
  await tester.tap(find.text('Confirm'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('negative start opens on Remove with 0:30', (tester) async {
    final r = await run(tester, -30, () async {
      expect(find.widgetWithText(TextField, '0'), findsOneWidget);
      expect(find.widgetWithText(TextField, '30'), findsOneWidget);
    });
    expect(r, -30);
  });

  testWidgets('switching to Add flips the sign', (tester) async {
    final r = await run(tester, -30, () async {
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
    });
    expect(r, 30);
  });

  testWidgets('typed hours and minutes combine', (tester) async {
    final r = await run(tester, 15, () async {
      await tester.enterText(find.widgetWithText(TextField, '0'), '1');
      await tester.enterText(find.widgetWithText(TextField, '15'), '05');
      await tester.pump();
    });
    expect(r, 65);
  });
}
