import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data_providers.dart';

/// How often the read-only status screens reload while the app is in front.
const liveRefreshEvery = Duration(seconds: 30);

/// Reloads the data that changes on its own (time used, devices online,
/// requests from the child). Riverpod keeps the old value on screen until
/// the new one arrives, so this does not flash a spinner. Providers nobody
/// is watching are already disposed, so invalidating them costs nothing.
/// Editable data (limits, schedules, the apps board) is left alone so a
/// reload never fights with what the parent is changing.
void refreshLiveData(WidgetRef ref) {
  ref.invalidate(dashboardProvider);
  ref.invalidate(appRequestsProvider);
  ref.invalidate(timeRequestsProvider);
  ref.invalidate(profileStatusProvider);
  ref.invalidate(appApprovalsProvider);
  ref.invalidate(agentsProvider);
}
