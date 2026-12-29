import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';

/// The version this build was released as (`--dart-define=APP_VERSION`), `dev` locally.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

/// Off in builds that update another way (F-Droid: `--dart-define=UPDATE_CHECK=false`),
/// whose APK is signed with a different key than the GitHub one.
const updateCheckBuilt = bool.fromEnvironment('UPDATE_CHECK', defaultValue: true);

const _latestUrl = 'https://api.github.com/repos/adambie/screenguard-mobile/releases/latest';
const _checkEvery = Duration(hours: 24);

/// A newer release than the installed one.
class UpdateInfo {
  final String version;
  /// The APK itself if the release has one, else the release page.
  final String url;
  const UpdateInfo(this.version, this.url);
}

/// `0.0.15` → [0, 0, 15]; null for anything else (e.g. `dev`).
List<int>? parseVersion(String v) {
  final parts = v.trim().replaceFirst(RegExp('^v'), '').split('.');
  if (parts.isEmpty || parts.length > 4) return null;
  final nums = parts.map(int.tryParse).toList();
  return nums.contains(null) ? null : nums.cast<int>();
}

/// Whether [latest] is newer than [current]; false if either isn't a version.
bool isNewer(String latest, String current) {
  final a = parseVersion(latest), b = parseVersion(current);
  if (a == null || b == null) return false;
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

/// The newer release in a GitHub "latest release" answer, or null.
UpdateInfo? updateFrom(Map<String, dynamic> release, String current) {
  final tag = release['tag_name'] as String?;
  if (tag == null || release['draft'] == true || release['prerelease'] == true) return null;
  final version = tag.replaceFirst(RegExp('^v'), '');
  if (!isNewer(version, current)) return null;
  String? apk;
  for (final a in (release['assets'] as List?) ?? const []) {
    final url = (a as Map<String, dynamic>)['browser_download_url'] as String?;
    if (url != null && url.endsWith('.apk')) apk = url;
  }
  final page = release['html_url'] as String?;
  final url = apk ?? page;
  return url == null ? null : UpdateInfo(version, url);
}

/// "Check for updates" in Settings (on by default).
class UpdateCheckNotifier extends StateNotifier<bool> {
  UpdateCheckNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('update_check') ?? true;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('update_check', value);
  }
}

final updateCheckProvider =
    StateNotifierProvider<UpdateCheckNotifier, bool>((ref) => UpdateCheckNotifier());

/// Asks GitHub for the latest release when the last answer is a day old, and
/// remembers it. Shared by the app and the background check, so both together
/// still ask at most once a day. Offline or GitHub down: tried again next time.
Future<void> refreshUpdateIfDue(SharedPreferences prefs) async {
  final last = prefs.getInt('update_checked_at') ?? 0;
  final now = DateTime.now().millisecondsSinceEpoch;
  if (now - last < _checkEvery.inMilliseconds) return;
  try {
    final r = await http.get(Uri.parse(_latestUrl), headers: {
      'Accept': 'application/vnd.github+json',
      'User-Agent': 'ScreenGuard-mobile',
    }).timeout(const Duration(seconds: 10));
    if (r.statusCode == 200) {
      final u = updateFrom(jsonDecode(r.body) as Map<String, dynamic>, appVersion);
      await prefs.setInt('update_checked_at', now);
      await prefs.setString('update_version', u?.version ?? '');
      await prefs.setString('update_url', u?.url ?? '');
    }
  } catch (_) {}
}

/// The newer version last seen on GitHub, or null.
UpdateInfo? cachedUpdate(SharedPreferences prefs) {
  final v = prefs.getString('update_version') ?? '';
  final url = prefs.getString('update_url') ?? '';
  return v.isNotEmpty && url.isNotEmpty && isNewer(v, appVersion) ? UpdateInfo(v, url) : null;
}

/// Whether this build looks for updates at all, and the parent left it on.
bool updateCheckOn(SharedPreferences prefs) =>
    updateCheckBuilt && parseVersion(appVersion) != null && prefs.getBool('update_check') != false;

/// A newer version, if any: asks GitHub at most once a day and remembers the
/// answer in between. Null when checking is off, offline, or up to date.
final updateProvider = FutureProvider<UpdateInfo?>((ref) async {
  if (!ref.watch(updateCheckProvider)) return null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.reload(); // the background check may have asked GitHub meanwhile
  if (!updateCheckOn(prefs)) return null;
  await refreshUpdateIfDue(prefs);
  return cachedUpdate(prefs);
});

/// Opens the download in the browser; the parent opens the file from there.
Future<void> openUpdate(UpdateInfo u) =>
    launchUrl(Uri.parse(u.url), mode: LaunchMode.externalApplication);

/// Shows "new version available" once per version, over whatever screen is up.
class UpdatePrompt extends ConsumerStatefulWidget {
  final Widget child;
  const UpdatePrompt({super.key, required this.child});

  @override
  ConsumerState<UpdatePrompt> createState() => _UpdatePromptState();
}

class _UpdatePromptState extends ConsumerState<UpdatePrompt> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<UpdateInfo?>>(updateProvider, (_, next) {
      final u = next.valueOrNull;
      if (u != null && !_shown) {
        _shown = true;
        _maybeShow(u);
      }
    });
    return widget.child;
  }

  Future<void> _maybeShow(UpdateInfo u) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('update_dismissed') == u.version || !mounted) return;
    final l = AppLocalizations.of(context);
    final download = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.system_update),
        title: Text(l.updateAvailableTitle),
        content: Text(l.updateAvailableBody(u.version, appVersion)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.updateLater)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.updateDownload)),
        ],
      ),
    );
    // asked once per version; About keeps offering it
    await prefs.setString('update_dismissed', u.version);
    if (download == true) await openUpdate(u);
  }
}
