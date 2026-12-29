import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/l10n.dart';
import 'package:screenguard/models.dart';
import 'package:screenguard/notifications.dart';
import 'package:screenguard/utils.dart';

void main() {
  const a = Notice(NoticeKind.time, 'a', 'A');
  const b = Notice(NoticeKind.time, 'b', 'B');

  test('only items not shown before are new', () {
    final first = newNotices([a], const []);
    expect(first.fresh.map((n) => n.key), ['a']);
    final again = newNotices([a], first.remember);
    expect(again.fresh, isEmpty, reason: 'still waiting: no second notification');
    final more = newNotices([a, b], again.remember);
    expect(more.fresh.map((n) => n.key), ['b']);
  });

  test('answered items are forgotten, so asking again notifies again', () {
    final gone = newNotices(const [], ['a', 'b']);
    expect(gone.remember, isEmpty);
    expect(newNotices([a], gone.remember).fresh.map((n) => n.key), ['a']);
  });

  test('time request parses and reads in the parent language', () {
    final r = TimeRequest.fromJson({
      'id': 'r1', 'profile_id': 'p1', 'profile_name': 'Ola', 'date': '2026-12-29',
      'group_id': 'g1', 'group_name': 'Games', 'group_builtin': 'games',
      'minutes': 15, 'status': 'pending', 'created_at': 1,
    });
    final en = AppLocalizations(const Locale('en'));
    final pl = AppLocalizations(const Locale('pl'));
    expect(timeRequestText(en, r.profileName, r.minutes,
            hasGroup: r.groupId != null, groupBuiltin: r.groupBuiltin, groupName: r.groupName),
        'Ola asks for 15 more minutes of Games');
    expect(timeRequestText(pl, 'Ola', 30), 'Ola prosi o 30 min więcej przy komputerze');
  });

  test('a new ask for the same app has a new key', () {
    final r1 = AppRequest.fromJson({'profile_id': 'p', 'profile_name': 'O', 'app_id': 'x', 'requested_at': 1});
    final r2 = AppRequest.fromJson({'profile_id': 'p', 'profile_name': 'O', 'app_id': 'x', 'requested_at': 2});
    expect(r1.requestedAt, isNot(r2.requestedAt));
  });
}
