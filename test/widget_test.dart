import 'package:flutter_test/flutter_test.dart';
import 'package:screenguard/models.dart';

void main() {
  test('profile defaults preserve tasks on lock to false when absent', () {
    final profile = Profile.fromJson({
      'profile': {'id': 'profile-id', 'display_name': 'Test'},
      'schedules': [],
      'daily_limits': [],
      'agent_users': [],
    });

    expect(profile.preserveTasksOnLock, isFalse);
  });

  test('profile parses preserve tasks on lock when enabled', () {
    final profile = Profile.fromJson({
      'profile': {'id': 'profile-id', 'display_name': 'Test'},
      'preserve_tasks_on_lock': true,
      'schedules': [],
      'daily_limits': [],
      'agent_users': [],
    });

    expect(profile.preserveTasksOnLock, isTrue);
  });

  test('unlock reverses the current negative net adjustment', () {
    expect(unlockAdjustmentFor(-90), 90);
  });

  test('unlock is unavailable without a negative net adjustment', () {
    expect(unlockAdjustmentFor(0), 0);
    expect(unlockAdjustmentFor(30), 0);
  });

  Map<String, dynamic> today([Map<String, dynamic> extra = const {}]) => {
        'date': '2026-12-16',
        'used_minutes': 10,
        'remaining_minutes': 50,
        'enforce': 'allow',
        ...extra,
      };

  test('old server without parent_lock key falls back to lock-now', () {
    final t = TodayStatus.fromJson(today());
    expect(t.parentLockSupported, false);
    expect(t.parentLocked, false);
  });

  test('parent_lock null means supported but not locked', () {
    final t = TodayStatus.fromJson(today({'parent_lock': null}));
    expect(t.parentLockSupported, true);
    expect(t.parentLocked, false);
  });

  test('parent lock until midnight vs until unlocked', () {
    final midnight = TodayStatus.fromJson(
        today({'enforce': 'lock', 'parent_lock': {'until': 1781647200}}));
    expect(midnight.parentLocked, true);
    expect(midnight.parentLockUntil, 1781647200);
    final open = TodayStatus.fromJson(
        today({'enforce': 'lock', 'parent_lock': {'until': null}}));
    expect(open.parentLocked, true);
    expect(open.parentLockUntil, isNull);
  });

  test('agent pairing fields: new server reports pairing_requested only', () {
    final a = Agent.fromJson({'id': 'a', 'pairing_requested': true});
    expect(a.pairingRequested, true);
    expect(a.pairingCode, isNull);
    final old = Agent.fromJson({'id': 'b', 'pairing_code': 'ABC123'});
    expect(old.pairingRequested, isNull);
    expect(old.pairingCode, 'ABC123');
  });
}
