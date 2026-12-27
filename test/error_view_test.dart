import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/api_client.dart';
import 'package:screenguard/l10n.dart';
import 'package:screenguard/widgets/error_view.dart';

void main() {
  final l = AppLocalizations(const Locale('en'));

  test('network failures become a sentence a parent can act on', () {
    expect(friendlyError(l, const SocketException('Connection refused')), l.errOffline);
    expect(friendlyError(l, TimeoutException('x')), l.errTimeout);
    expect(friendlyError(l, const ApiException(502, 'Bad gateway')), l.errServer);
    expect(friendlyError(l, StateError('boom')), l.errUnexpected);
  });

  test("the server's own 4xx message is kept", () {
    expect(friendlyError(l, const ApiException(409, 'Name already taken')),
        'Name already taken');
  });

  testWidgets('details show the technical text only on tap', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ErrorView(error: SocketException('Connection refused')))));
    expect(find.textContaining('Connection refused'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pump();
    expect(find.textContaining('Connection refused'), findsOneWidget);
  });
}
