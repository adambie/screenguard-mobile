import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/models.dart';
import 'package:screenguard/utils.dart';

void main() {
  group('cleanDomain (same rules as the web UI)', () {
    test('strips scheme, www, path, port and case', () {
      expect(cleanDomain('https://www.TikTok.com/@x'), 'tiktok.com');
      expect(cleanDomain('  youtube.com:443/watch?v=1 '), 'youtube.com');
      expect(cleanDomain('m.facebook.com'), 'm.facebook.com');
      expect(cleanDomain('user@roblox.com'), 'roblox.com');
    });
    test('rejects what is not a domain', () {
      expect(cleanDomain(''), isNull);
      expect(cleanDomain('tiktok'), isNull);
      expect(cleanDomain('not a site.com'), isNull);
    });
  });

  test('summarizeWeek merges equal neighbouring days and skips nulls', () {
    String d(int i) => ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i];
    expect(summarizeWeek(['2h', '2h', '2h', '2h', '2h', '3h', '3h'], d),
        'Mon–Fri 2h · Sat–Sun 3h');
    expect(summarizeWeek([null, '1h', null, null, null, null, null], d), 'Tue 1h');
    expect(summarizeWeek(List.filled(7, null), d), '');
  });

  test('apps board: groups, blocked group, apps without a group', () {
    final b = AppsBoard.fromJson({
      'today': '2026-12-16',
      'weekday': 2,
      'apps': [
        {'app_id': 'steam:440', 'name': 'TF2', 'group': 'g1', 'today_seconds': 600},
        {'app_id': 'desktop:firefox', 'name': 'Firefox', 'group': null},
        {'app_id': 'flatpak:x', 'name': 'appX', 'group': 'gb', 'categories': ['GTK', 'Game']},
      ],
      'groups': [
        {'id': 'g1', 'name': 'Games', 'builtin': 'games',
         'limits': [{'day_of_week': 2, 'allowed_minutes': 60}], 'adjustment_today': 15},
        {'id': 'gb', 'name': 'Blocked', 'builtin': 'blocked', 'limits': []},
      ],
    });
    expect(b.blockedGroup?.id, 'gb');
    expect(b.appsIn(null).map((a) => a.name), ['Firefox']);
    expect(b.groups.first.limitOn(2), 60);
    expect(b.groups.first.limitOn(3), isNull);
    expect(b.apps.map((a) => a.name), ['appX', 'Firefox', 'TF2']); // sorted, case-insensitive
    expect(b.app('steam:440')!.subtitle, 'Steam');
    expect(b.app('flatpak:x')!.subtitle, 'Flatpak');
  });

  test('apps board: only apps in a group with a limit count as limited', () {
    final b = AppsBoard.fromJson({
      'apps': [
        {'app_id': 'steam:440', 'name': 'TF2', 'group': 'g1'},
        {'app_id': 'desktop:calc', 'name': 'Calculator', 'group': 'gt'},
        {'app_id': 'desktop:settings', 'name': 'Settings', 'group': 'gs'},
        {'app_id': 'desktop:clocks', 'name': 'Clocks', 'group': 'gb'},
        {'app_id': 'desktop:firefox', 'name': 'Firefox', 'group': null},
      ],
      'groups': [
        {'id': 'g1', 'name': 'Games', 'builtin': 'games',
         'limits': [{'day_of_week': 2, 'allowed_minutes': 60}]},
        {'id': 'gt', 'name': 'Tools', 'builtin': 'tools', 'limits': []},
        {'id': 'gs', 'name': 'System', 'builtin': 'system'},
        {'id': 'gb', 'name': 'Blocked', 'builtin': 'blocked',
         'limits': [{'day_of_week': 2, 'allowed_minutes': 0}]},
      ],
    });
    expect(b.limitedCount, 1); // TF2; Tools, System and Blocked don't count
  });

  test('approvals: only pending apps count as new', () {
    final a = AppApprovals.fromJson({
      'enabled': true,
      'apps': [
        {'app_id': 'a', 'status': 'pending'},
        {'app_id': 'b', 'status': 'approved'},
      ],
    });
    expect(a.enabled, true);
    expect(a.pending, {'a'});
  });
}
