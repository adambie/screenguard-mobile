import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'api_client.dart';
import 'auth_provider.dart';
import 'data_providers.dart';
import 'l10n.dart';
import 'models.dart';
import 'update_check.dart';
import 'utils.dart';

/// Notifications without Google's push service: Android's WorkManager wakes the
/// app about every 15 minutes (less often while the phone is idle), the app asks
/// the server what is waiting, and shows what it hasn't shown before. Needs no
/// server change and no other app; a phone away from the home network simply
/// finds nothing until it is back.

const _task = 'screenguard-check';
const _checkEvery = Duration(minutes: 15);

/// What a notification opens when tapped.
enum NoticeKind { time, app, device, update }

/// Payload of a tapped notification, for the main screen to act on.
final notificationTap = ValueNotifier<NoticeKind?>(null);

final _plugin = FlutterLocalNotificationsPlugin();

const _channelRequests = 'requests';
const _channelUpdates = 'updates';

Future<void> _initPlugin({DidReceiveNotificationResponseCallback? onTap}) =>
    _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: onTap,
    );

NoticeKind? _kindOf(String? payload) {
  for (final k in NoticeKind.values) {
    if (k.name == payload) return k;
  }
  return null;
}

/// Called once from `main()`: registers the background job and picks up the
/// notification that launched the app, if one did.
Future<void> initNotifications() async {
  if (!Platform.isAndroid) return;
  try {
    await Workmanager().initialize(notificationsDispatcher);
    await _initPlugin(onTap: (r) => notificationTap.value = _kindOf(r.payload));
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      notificationTap.value = _kindOf(launch!.notificationResponse?.payload);
    }
  } catch (e) {
    debugPrint('notifications: init failed: $e');
  }
}

/// Starts the periodic check (kept if already scheduled) and asks for the
/// Android 13+ permission to show notifications.
Future<void> startBackgroundChecks() async {
  if (!Platform.isAndroid) return;
  try {
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await Workmanager().registerPeriodicTask(
      _task,
      _task,
      frequency: _checkEvery,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  } catch (e) {
    debugPrint('notifications: schedule failed: $e');
  }
}

/// Stops the periodic check (switched off, signed out, other server).
Future<void> stopBackgroundChecks({bool forgetShown = false}) async {
  if (!Platform.isAndroid) return;
  try {
    await Workmanager().cancelByUniqueName(_task);
    if (forgetShown) {
      final prefs = await SharedPreferences.getInstance();
      for (final k in NoticeKind.values) {
        await prefs.remove(_shownKey(k));
      }
    }
  } catch (e) {
    debugPrint('notifications: cancel failed: $e');
  }
}

/// "Notifications" in Settings (on by default).
class NotificationsNotifier extends StateNotifier<bool> {
  NotificationsNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('notifications') ?? true;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    value ? await startBackgroundChecks() : await stopBackgroundChecks();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, bool>((ref) => NotificationsNotifier());

/// Runs in a background isolate of its own: no Riverpod, no widgets.
@pragma('vm:entry-point')
void notificationsDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    try {
      await checkAndNotify();
    } catch (e) {
      debugPrint('notifications: check failed: $e');
    }
    return true; // a failed check just waits for the next one
  });
}

String _shownKey(NoticeKind k) => 'notified_${k.name}';

/// One item that may deserve a notification.
class Notice {
  final NoticeKind kind;
  /// Stable while the item waits, so it is shown once.
  final String key;
  final String text;
  const Notice(this.kind, this.key, this.text);
}

/// What the server has waiting for the parent, as notices.
Future<List<Notice>> serverNotices(ApiClient client, AppLocalizations l) async {
  final out = <Notice>[];
  for (final r in await fetchTimeRequests(client)) {
    out.add(Notice(
      NoticeKind.time,
      r.id,
      timeRequestText(l, r.profileName, r.minutes,
          hasGroup: r.groupId != null, groupBuiltin: r.groupBuiltin, groupName: r.groupName),
    ));
  }
  for (final r in await fetchAppRequests(client)) {
    out.add(Notice(NoticeKind.app, '${r.profileId}/${r.appId}/${r.requestedAt ?? ''}',
        l.childTriedApp(r.profileName, r.name)));
  }
  final agents = (await client.get('/agents') as Map<String, dynamic>)['agents'] as List? ?? const [];
  for (final a in agents) {
    final agent = Agent.fromJson(a as Map<String, dynamic>);
    if (agent.status != 'pending') continue;
    final name = agent.displayName.isNotEmpty ? agent.displayName : agent.hostname;
    out.add(Notice(NoticeKind.device, agent.id, l.notifDeviceBody(name)));
  }
  return out;
}

/// Which of [current] are new against [shown], and what to remember next:
/// only what is still waiting, so the list never grows and an item answered
/// and asked again notifies again.
({List<Notice> fresh, List<String> remember}) newNotices(
    List<Notice> current, List<String> shown) {
  final seen = shown.toSet();
  return (
    fresh: [for (final n in current) if (!seen.contains(n.key)) n],
    remember: [for (final n in current) n.key],
  );
}

AppLocalizations _localizations(SharedPreferences prefs) {
  final code = prefs.getString('app_language') ?? Platform.localeName.split(RegExp('[_-]')).first;
  final supported = AppLocalizations.supportedLocales.map((l) => l.languageCode);
  return AppLocalizations(Locale(supported.contains(code) ? code : 'en'));
}

/// One background check: the server's requests, then (GitHub builds) updates.
Future<void> checkAndNotify() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.reload(); // the app may have changed settings since this isolate last ran
  if (!(prefs.getBool('notifications') ?? true)) return;
  final l = _localizations(prefs);
  await _initPlugin();
  // Refused by the parent: nothing would be seen, so nothing counts as shown
  // (and the in-app update dialog keeps asking).
  final allowed = await _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.areNotificationsEnabled();
  if (allowed != true) return;

  final server = prefs.getString('server_url');
  String? token;
  try {
    token = await const FlutterSecureStorage().read(key: 'auth_token');
  } catch (_) {}
  if (server != null && token != null) {
    List<Notice>? current;
    try {
      current = await serverNotices(ApiClient(baseUrl: server, token: token), l);
    } on UnauthorizedException {
      final fresh = await storedRelogin(server); // token expired since the app last ran
      if (fresh != null) current = await serverNotices(ApiClient(baseUrl: server, token: fresh), l);
    } catch (_) {
      // offline or away from home: nothing is forgotten, try next time
    }
    if (current != null) {
      for (final kind in [NoticeKind.time, NoticeKind.app, NoticeKind.device]) {
        final mine = [for (final n in current) if (n.kind == kind) n];
        final r = newNotices(mine, prefs.getStringList(_shownKey(kind)) ?? const []);
        // all that waits, so a second request doesn't hide the first
        if (r.fresh.isNotEmpty) await _show(l, kind, mine);
        if (mine.isEmpty) await _plugin.cancel(id: kind.index); // answered meanwhile
        await prefs.setStringList(_shownKey(kind), r.remember);
      }
    }
  }

  if (updateCheckOn(prefs)) {
    await refreshUpdateIfDue(prefs);
    final u = cachedUpdate(prefs);
    if (u != null &&
        prefs.getString(_shownKey(NoticeKind.update)) != u.version &&
        prefs.getString('update_dismissed') != u.version) { // already seen in the app
      await _plugin.show(
        id: NoticeKind.update.index,
        title: l.updateAvailableTitle,
        body: l.updateAvailableShort(u.version),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(_channelUpdates, l.notifChannelUpdates),
        ),
        payload: NoticeKind.update.name,
      );
      await prefs.setString(_shownKey(NoticeKind.update), u.version);
      // told once: the in-app dialog doesn't ask again for this version
      await prefs.setString('update_dismissed', u.version);
    }
  }
}

Future<void> _show(AppLocalizations l, NoticeKind kind, List<Notice> waiting) {
  final title = switch (kind) {
    NoticeKind.time => l.notifTimeTitle,
    NoticeKind.app => l.notifAppTitle,
    _ => l.notifDeviceTitle,
  };
  final body = waiting.map((n) => n.text).join('\n');
  return _plugin.show(
    id: kind.index,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channelRequests,
        l.notifChannelRequests,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
    ),
    payload: kind.name,
  );
}
