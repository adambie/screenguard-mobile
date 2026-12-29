import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n.dart';
import '../live_refresh.dart';
import '../notifications.dart';
import '../update_check.dart';
import '../whats_new.dart';
import 'about_screen.dart';
import 'agents_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';

/// The selected bottom tab, so other screens can switch it (0 profiles, 1 devices).
final mainTabProvider = StateProvider<int>((ref) => 0);

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    notificationTap.addListener(_onNotificationTap);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _onNotificationTap(); // the notification that launched the app
      // first, so the parent knows why Android then asks about notifications
      if (mounted) await showWhatsNew(context);
      // signed in: (re)start the background check unless switched off
      final p = await SharedPreferences.getInstance();
      if (p.getBool('notifications') ?? true) await startBackgroundChecks();
    });
  }

  /// Opens what a tapped notification is about.
  Future<void> _onNotificationTap() async {
    final kind = notificationTap.value;
    if (kind == null || !mounted) return;
    notificationTap.value = null;
    Navigator.of(context).popUntil((r) => r.isFirst);
    refreshLiveData(ref);
    if (kind == NoticeKind.update) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final u = cachedUpdate(prefs);
      if (u != null) await openUpdate(u);
      return;
    }
    ref.read(mainTabProvider.notifier).state = kind == NoticeKind.device ? 1 : 0;
  }

  @override
  void dispose() {
    notificationTap.removeListener(_onNotificationTap);
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(liveRefreshEvery, (_) => refreshLiveData(ref));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshLiveData(ref);
      _startTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _select(int i) {
    if (i != ref.read(mainTabProvider)) refreshLiveData(ref);
    ref.read(mainTabProvider.notifier).state = i;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final index = ref.watch(mainTabProvider);
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const [
          DashboardScreen(),
          AgentsScreen(),
          SettingsScreen(),
          AboutScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: l.profiles,
          ),
          NavigationDestination(
            icon: const Icon(Icons.computer_outlined),
            selectedIcon: const Icon(Icons.computer),
            label: l.devices,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.settings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline),
            selectedIcon: const Icon(Icons.info),
            label: l.about,
          ),
        ],
      ),
    );
  }
}
