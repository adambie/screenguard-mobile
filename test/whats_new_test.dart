import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/l10n.dart';
import 'package:screenguard/whats_new.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showWhatsNew(context),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.pumpAndSettle(); // the translations load
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('an updated app tells the news once', (tester) async {
    SharedPreferences.setMockInitialValues({'server_url': 'http://x'});
    await initWhatsNew();
    await open(tester);
    expect(find.text("What's new"), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text("What's new"), findsNothing);
  });

  testWidgets('a fresh install is told nothing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await initWhatsNew();
    await open(tester);
    expect(find.text("What's new"), findsNothing);
  });
}
