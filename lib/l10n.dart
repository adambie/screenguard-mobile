import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(const Locale('en'));

  /// The localization the app is showing, as resolved by MaterialApp. For
  /// code without a BuildContext, such as error messages built in ApiClient.
  static AppLocalizations current = AppLocalizations(const Locale('en'));

  static const delegate = _AppLocalizationsDelegate();

  static const supportedLocales = [
    Locale('en'), Locale('pl'), Locale('es'),
    Locale('fr'), Locale('de'), Locale('pt'),
  ];

  String _t(String key) {
    final code = locale.languageCode;
    return (_strings[code] ?? _strings['en']!)[key] ?? _strings['en']![key] ?? key;
  }

  // Time requests (#23) and notifications
  String get timeRequestsTitle => _t('timeRequestsTitle');
  String asksMoreComputer(String child, int n) => _t('asksMoreComputer').replaceAll('{child}', child).replaceAll('{n}', '$n');
  String asksMoreGroup(String child, int n, String group) =>
      _t('asksMoreGroup').replaceAll('{child}', child).replaceAll('{n}', '$n').replaceAll('{group}', group);
  String get addRequestedTime => _t('addRequestedTime');
  String get givePass => _t('givePass');
  String get sayNo => _t('sayNo');
  String requestAdded(int n) => _t('requestAdded').replaceAll('{n}', '$n');
  String allowedUntil(String time) => _t('allowedUntil').replaceAll('{time}', time);
  String passGiven(int n) => _t('passGiven').replaceAll('{n}', '$n');
  String get requestDeclined => _t('requestDeclined');
  String get requestGone => _t('requestGone');
  String get requestGroupNoTime => _t('requestGroupNoTime');
  String get notifications => _t('notifications');
  String get notificationsHint => _t('notificationsHint');
  String get whatsNewTitle => _t('whatsNewTitle');
  String get whatsNewText => _t('whatsNewText');
  String get notifTimeTitle => _t('notifTimeTitle');
  String get notifAppTitle => _t('notifAppTitle');
  String get notifDeviceTitle => _t('notifDeviceTitle');
  String notifDeviceBody(String name) => _t('notifDeviceBody').replaceAll('{name}', name);
  String get notifChannelRequests => _t('notifChannelRequests');
  String get notifChannelUpdates => _t('notifChannelUpdates');

  // Navigation
  String get profiles => _t('profiles');
  String get devices => _t('devices');
  String get settings => _t('settings');

  // Common
  String get cancel => _t('cancel');
  String get save => _t('save');
  String get confirm => _t('confirm');
  String get retry => _t('retry');
  String get signOut => _t('signOut');
  String get changeServer => _t('changeServer');
  String get create => _t('create');
  String get send => _t('send');
  String get connect => _t('connect');
  String get rename => _t('rename');
  String get delete => _t('delete');
  String get failedToLoad => _t('failedToLoad');
  String get windowEndBeforeStart => _t('windowEndBeforeStart');
  String get errOffline => _t('errOffline');
  String get errTimeout => _t('errTimeout');
  String get errServer => _t('errServer');
  String get errUnexpected => _t('errUnexpected');
  String get details => _t('details');
  String get hideDetails => _t('hideDetails');
  String get insecureHttp => _t('insecureHttp');
  String get refresh => _t('refresh');
  String get previousWeek => _t('previousWeek');
  String get nextWeek => _t('nextWeek');
  String get editWindow => _t('editWindow');
  String get deleteWindow => _t('deleteWindow');
  String get now => _t('now');

  // Server setup
  String get connectToServer => _t('connectToServer');
  String get findServerDesc => _t('findServerDesc');
  String get nearbyServers => _t('nearbyServers');
  String get scan => _t('scan');
  String get noServersFound => _t('noServersFound');
  String get manualEntry => _t('manualEntry');
  String get serverAddress => _t('serverAddress');
  String get serverAddressHint => _t('serverAddressHint');
  String get connectManually => _t('connectManually');
  String cannotReachAt(String url) => _t('cannotReachAt').replaceAll('{url}', url);
  String get cannotReachAddr => _t('cannotReachAddr');
  String get useCloud => _t('useCloud');
  String get cannotReachCloud => _t('cannotReachCloud');
  String get useCloudDesc => _t('useCloudDesc');
  String get orSelfHosted => _t('orSelfHosted');

  // Login
  String get signIn => _t('signIn');
  String get createAdmin => _t('createAdmin');
  String get createAdminDesc => _t('createAdminDesc');
  String get signInDesc => _t('signInDesc');
  String get username => _t('username');
  String get password => _t('password');
  String get createAccount => _t('createAccount');
  String get connectionError => _t('connectionError');
  String get noAnswerMaybeSaved => _t('noAnswerMaybeSaved');

  // Dashboard
  String get newProfile => _t('newProfile');
  String get profileNameLabel => _t('profileNameLabel');
  String get noProfilesYet => _t('noProfilesYet');
  String get locked => _t('locked');
  String get profileTitle => _t('profileTitle');
  String devicesWaiting(int n) => _t('devicesWaiting').replaceAll('{n}', '$n');
  String devicesOnline(int a, int b) =>
      _t('devicesOnline').replaceAll('{a}', '$a').replaceAll('{b}', '$b');
  String usedNoLimit(String u) => _t('usedNoLimit').replaceAll('{u}', u);
  String usedWithLimit(String u, String r, String l) =>
      _t('usedWithLimit').replaceAll('{u}', u).replaceAll('{r}', r).replaceAll('{l}', l);

  // Profile detail
  String get today => _t('today');
  String get noLimit => _t('noLimit');
  String get adjust => _t('adjust');
  String get reset => _t('reset');
  String get apply => _t('apply');
  String get lockNow => _t('lockNow');
  String get lockNowConfirmTitle => _t('lockNowConfirmTitle');
  String get lockNowConfirmBody => _t('lockNowConfirmBody');
  String get unlock => _t('unlock');
  String get unlockConfirmTitle => _t('unlockConfirmTitle');
  String get unlockConfirmBody => _t('unlockConfirmBody');
  String get message => _t('message');
  String get sendMessage => _t('sendMessage');
  String get messageToUser => _t('messageToUser');
  String get messageSent => _t('messageSent');
  String get timeAdjusted => _t('timeAdjusted');
  String get screenTimeLocked => _t('screenTimeLocked');
  String get screenTimeUnlocked => _t('screenTimeUnlocked');
  String usedOf(String u) => _t('usedOf').replaceAll('{u}', u);
  String usedOfLimit(String u, String l) =>
      _t('usedOfLimit').replaceAll('{u}', u).replaceAll('{l}', l);
  String timeAdjustment(String a) => _t('timeAdjustmentLabel').replaceAll('{a}', a);
  String get limitsSaved => _t('limitsSaved');
  String get scheduleSaved => _t('scheduleSaved');
  String get languageSaved => _t('languageSaved');
  String get notifLanguage => _t('notifLanguage');
  String get keepTasksRunning => _t('keepTasksRunning');
  String get keepTasksRunningHint => _t('keepTasksRunningHint');
  String get graceMinutesLabel => _t('graceMinutesLabel');
  String get graceMinutesHint => _t('graceMinutesHint');
  String get graceMinutesSaved => _t('graceMinutesSaved');
  String get lockBehaviorSaved => _t('lockBehaviorSaved');
  String get linkedAccounts => _t('linkedAccounts');
  String get renameProfile => _t('renameProfile');
  String get deleteProfileTitle => _t('deleteProfileTitle');
  String get deleteProfileBody => _t('deleteProfileBody');

  // Daily limits widget
  String get dailyLimits => _t('dailyLimits');
  String get dailyLimitsDesc => _t('dailyLimitsDesc');
  String get saveLimits => _t('saveLimits');
  String get noLimitShort => _t('noLimitShort');
  String get blocked => _t('blocked');
  String get block => _t('block');
  String get clear => _t('clear');
  String get addLimit => _t('addLimit');

  // Schedule widget
  String get timeWindows => _t('timeWindows');
  String get timeWindowsDesc => _t('timeWindowsDesc');
  String get noWindows => _t('noWindows');
  String get addWindow => _t('addWindow');
  String get saveWindows => _t('saveWindows');
  String get addTimeWindow => _t('addTimeWindow');
  String get editTimeWindow => _t('editTimeWindow');
  String get dayLabel => _t('dayLabel');
  String get start => _t('start');
  String get end => _t('end');

  // Usage chart
  String get chartUsage => _t('chartUsage');

  // Agents screen
  String get noDevicesYet => _t('noDevicesYet');
  String get noDevicesDesc => _t('noDevicesDesc');
  String userCount(int n) => _t('userCount').replaceAll('{n}', '$n');
  String get statusPending => _t('statusPending');
  String get statusRemoving => _t('statusRemoving');
  String get statusDisabled => _t('statusDisabled');
  String get statusOnline => _t('statusOnline');
  String get statusOffline => _t('statusOffline');

  // Agent detail
  String get deviceTitle => _t('deviceTitle');
  String get waitingApproval => _t('waitingApproval');
  String get pairingCode => _t('pairingCode');
  String get acceptDevice => _t('acceptDevice');
  String get managedUsers => _t('managedUsers');
  String get noUsersYet => _t('noUsersYet');
  String get renameDevice => _t('renameDevice');
  String get deleteDeviceTitle => _t('deleteDeviceTitle');
  String get deleteDeviceBody => _t('deleteDeviceBody');
  String get forceRemoveTitle => _t('forceRemoveTitle');
  String get forceRemoveBody => _t('forceRemoveBody');
  String get forceRemoveMenu => _t('forceRemoveMenu');
  String get userLinked => _t('userLinked');
  String get userUnlinked => _t('userUnlinked');
  String get deviceAccepted => _t('deviceAccepted');
  String get deletionCancelled => _t('deletionCancelled');
  String get unmanaged => _t('unmanaged');
  String get undoDeletion => _t('undoDeletion');
  String get copiedToClipboard => _t('copiedToClipboard');
  String get lastSeen => _t('lastSeen');
  String get timezone => _t('timezone');
  String get agentVersion => _t('agentVersion');
  String get machineId => _t('machineId');
  String get copyId => _t('copyId');
  String get statusPendingApproval => _t('statusPendingApproval');
  String get statusPendingRemoval => _t('statusPendingRemoval');

  // Agent logs
  String get recentLogs => _t('recentLogs');
  String get loadLogs => _t('loadLogs');
  String get refreshLogs => _t('refreshLogs');
  String get agentOfflineLogs => _t('agentOfflineLogs');
  String get logsEmpty => _t('logsEmpty');
  String get showAgentLogs => _t('showAgentLogs');
  String get showAgentLogsHint => _t('showAgentLogsHint');
  String get updateAvailable => _t('updateAvailable');
  String get updateAgent => _t('updateAgent');
  String get updateAgentTitle => _t('updateAgentTitle');
  String get updateAgentBody => _t('updateAgentBody');
  String get updateTriggered => _t('updateTriggered');

  // Web filter
  String get webFilter => _t('webFilter');
  String get webFilterAvailable => _t('webFilterAvailable');
  String get webFilterUnavailable => _t('webFilterUnavailable');

  // Blocked sites
  String get blockedSites => _t('blockedSites');
  String get noBlockedSites => _t('noBlockedSites');
  String get addSite => _t('addSite');
  String get domainHint => _t('domainHint');
  String get domainAdded => _t('domainAdded');
  String get domainDeleted => _t('domainDeleted');
  String get confirmRemoveDomain => _t('confirmRemoveDomain');

  // Localized time ago
  String timeAgo(int? unixSeconds) {
    if (unixSeconds == null) return _t('never');
    final dt = DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000);
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return _t('justNow');
    if (diff.inMinutes < 60) return _t('minutesAgo').replaceAll('{n}', '${diff.inMinutes}');
    if (diff.inHours < 24) return _t('hoursAgo').replaceAll('{n}', '${diff.inHours}');
    if (diff.inDays < 7) return _t('daysAgo').replaceAll('{n}', '${diff.inDays}');
    return '${dt.day}/${dt.month}';
  }

  // Day names
  String dayShort(int dow) => _t('day${dow.clamp(0, 6)}');
  String dayFull(int dow) => _t('dayFull${dow.clamp(0, 6)}');
  String dayLetter(int dow) => _t('dayLetter${dow.clamp(0, 6)}');

  // About
  String get about => _t('about');
  String get aboutTitle => _t('aboutTitle');
  String get appDescription => _t('appDescription');
  String get author => _t('author');
  String get version => _t('version');
  String get sourceCode => _t('sourceCode');
  String get licenses => _t('licenses');

  // Settings
  String get settingsTitle => _t('settingsTitle');
  String get appearance => _t('appearance');
  String get theme => _t('theme');
  String get themeSystem => _t('themeSystem');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get language => _t('language');
  String get appLanguage => _t('appLanguage');
  String get languageAuto => _t('languageAuto');
  String get account => _t('account');

  // Admin timezone
  String get adminTimezone => _t('adminTimezone');
  String get selectTimezone => _t('selectTimezone');
  String get search => _t('search');
  String get notSet => _t('notSet');

  // ---------------------------------------------------------------------------
  // Pairing
  String get enterPairingCode => _t('enterPairingCode');
  String get enterPairingCodeHint => _t('enterPairingCodeHint');
  String wrongPairingCode(int n) => _t('wrongPairingCode').replaceAll('{n}', '$n');
  String get pairingCodeExpired => _t('pairingCodeExpired');
  String get deviceNotWaiting => _t('deviceNotWaiting');

  // Parent lock
  String get lock => _t('lock');
  String get lockToday => _t('lockToday');
  String get lockTodayDesc => _t('lockTodayDesc');
  String get lockUntilUnlocked => _t('lockUntilUnlocked');
  String get lockUntilUnlockedDesc => _t('lockUntilUnlockedDesc');
  String get lockKeepsTime => _t('lockKeepsTime');
  String get lockedUntilMidnight => _t('lockedUntilMidnight');
  String get lockedUntilUnlocked => _t('lockedUntilUnlocked');
  String get restoreTime => _t('restoreTime');

  // Exact time adjustment
  String get adjustTimeTitle => _t('adjustTimeTitle');
  String get addTime => _t('addTime');
  String get removeTime => _t('removeTime');
  String get hoursShort => _t('hoursShort');
  String get minutesShort => _t('minutesShort');

  String get moreSettings => _t('moreSettings');
  String get moreSettingsDesc => _t('moreSettingsDesc');

  String get updateAvailableLong => _t('updateAvailableLong');
  String get updateNeedsOnline => _t('updateNeedsOnline');
  String get updateNow => _t('updateNow');

  // Apps & web pages boards
  String get allow => _t('allow');
  String get allowed => _t('allowed');
  String get keepBlocked => _t('keepBlocked');
  String get siteRemove => _t('siteRemove');
  String siteRemoved(String site) => _t('siteRemoved').replaceAll('{site}', site);
  String get siteInvalid => _t('siteInvalid');
  String get sitesBlockedHint => _t('sitesBlockedHint');
  String get sitesAllowedHint => _t('sitesAllowedHint');
  String get sitesEmptyBlocked => _t('sitesEmptyBlocked');
  String boardMoved(String app, String group) => _t('boardMoved').replaceAll('{app}', app).replaceAll('{group}', group);
  String get undo => _t('undo');
  String get boardError => _t('boardError');
  String get newGroupName => _t('newGroupName');
  String get groupGames => _t('groupGames');
  String get groupBrowsers => _t('groupBrowsers');
  String get updateAvailableTitle => _t('updateAvailableTitle');
  String updateAvailableBody(String version, String current) =>
      _t('updateAvailableBody').replaceAll('{version}', version).replaceAll('{current}', current);
  String updateAvailableShort(String version) => _t('updateAvailableShort').replaceAll('{version}', version);
  String get updateDownload => _t('updateDownload');
  String get updateDownloadHint => _t('updateDownloadHint');
  String get updateLater => _t('updateLater');
  String get checkUpdates => _t('checkUpdates');
  String get checkUpdatesHint => _t('checkUpdatesHint');
  String get groupTools => _t('groupTools');
  String get groupSystem => _t('groupSystem');
  String get blockNewApps => _t('blockNewApps');
  String get blockNewConfirmEmpty => _t('blockNewConfirmEmpty');
  String get blockedNewHere => _t('blockedNewHere');
  String get newBadge => _t('newBadge');
  String newAppsBlocked(int n) => _t('newAppsBlocked').replaceAll('{n}', '$n');
  String childTriedApp(String child, String app) => _t('childTriedApp').replaceAll('{child}', child).replaceAll('{app}', app);
  String get blockNewOn => _t('blockNewOn');
  String get blockNewOff => _t('blockNewOff');
  String usedOfToday(String used, String limit) => _t('usedOfToday').replaceAll('{used}', used).replaceAll('{limit}', limit);
  String usedToday(String used) => _t('usedToday').replaceAll('{used}', used);
  String get blockedToday => _t('blockedToday');
  String get extraToday => _t('extraToday');
  String get webPages => _t('webPages');
  String get apps => _t('apps');
  String appsOf(String name) => _t('appsOf').replaceAll('{name}', name);
  String appsCount(int n) => _t('appsCount').replaceAll('{n}', '$n');
  String appsBlockedCount(int n) => _t('appsBlockedCount').replaceAll('{n}', '$n');
  String appsLimitedCount(int n) => _t('appsLimitedCount').replaceAll('{n}', '$n');
  String newCount(int n) => _t('newCount').replaceAll('{n}', '$n');
  String get newAppsAreBlocked => _t('newAppsAreBlocked');
  String get appsHint => _t('appsHint');
  String get appsAllowedHint => _t('appsAllowedHint');
  String get appsEmptyBlocked => _t('appsEmptyBlocked');
  String get appsEmptyGroup => _t('appsEmptyGroup');
  String get appsEmptyAllowed => _t('appsEmptyAllowed');
  String get appsNoneYet => _t('appsNoneYet');
  String get appsUnsupported => _t('appsUnsupported');
  String get allowNoLimit => _t('allowNoLimit');
  String moveToGroup(String group) => _t('moveToGroup').replaceAll('{group}', group);
  String get newGroup => _t('newGroup');
  String get newGroupEllipsis => _t('newGroupEllipsis');
  String nowIn(String group) => _t('nowIn').replaceAll('{group}', group);
  String get blockNewHintOn => _t('blockNewHintOn');
  String get blockNewHintOff => _t('blockNewHintOff');
  String deleteGroupTitle(String group) => _t('deleteGroupTitle').replaceAll('{group}', group);
  String get deleteGroupBody => _t('deleteGroupBody');
  String get groupLimitsDesc => _t('groupLimitsDesc');
  String get sitesHint => _t('sitesHint');
  String get sitesEmptyAllowed => _t('sitesEmptyAllowed');

  String webPagesOf(String name) => _t('webPagesOf').replaceAll('{name}', name);
  String sitesBlockedCount(int n) => _t('sitesBlockedCount').replaceAll('{n}', '$n');
  String sitesAllowedCount(int n) => _t('sitesAllowedCount').replaceAll('{n}', '$n');

  String get daysLabel => _t('daysLabel');
  String get everyDay => _t('everyDay');

  static const _en = <String, String>{
    'profiles': 'Profiles', 'devices': 'Devices', 'settings': 'Settings',
    'cancel': 'Cancel', 'save': 'Save', 'confirm': 'Confirm',
    'errOffline': 'Can\'t reach the server. Check the phone\'s network connection.',
    'errTimeout': 'The server didn\'t answer in time. Try again.',
    'errServer': 'The server ran into a problem. Try again later.',
    'errUnexpected': 'Something went wrong.',
    'details': 'Details',
    'hideDetails': 'Hide details',
    'insecureHttp': 'This connection isn\'t encrypted (http). Use it only on your home network.',
    'refresh': 'Refresh',
    'previousWeek': 'Previous week',
    'nextWeek': 'Next week',
    'editWindow': 'Edit time window',
    'deleteWindow': 'Delete time window',
    'windowEndBeforeStart': 'The end must be later than the start. For “until midnight”, use 23:59.',
    'timeRequestsTitle': 'Requests for more time',
    'asksMoreComputer': '{child} asks for {n} more minutes on the computer',
    'asksMoreGroup': '{child} asks for {n} more minutes of {group}',
    'addRequestedTime': 'Add time',
    'givePass': 'Give a pass',
    'sayNo': 'No',
    'requestAdded': 'Added {n} minutes.',
    'allowedUntil': 'Allowed until {time} today.',
    'passGiven': 'Pass given: {n} min with no limits.',
    'requestDeclined': 'Request declined.',
    'requestGone': 'This request was already answered or has expired.',
    'requestGroupNoTime': 'That group has no time limit today, so there is nothing to add. Give a pass or say no.',
    'notifications': 'Notifications',
    'notificationsHint': 'Experimental. About every 15 minutes, asks the server about requests from children and new devices. Android may ask less often while the phone is not in use.',
    'whatsNewTitle': 'What\'s new',
    'whatsNewText': 'Notifications (experimental): the app now tells you when your child asks for more time or an app, and when a new computer waits for approval.\n\nIt checks your server about every 15 minutes, sometimes much later, and only when it can reach it. Switch off in Settings.\n\nYou can now also answer requests for more time here (self-hosted server 0.10.36 or later).',
    'notifTimeTitle': 'Request for more time',
    'notifAppTitle': 'App waiting for your answer',
    'notifDeviceTitle': 'New device waiting for approval',
    'notifDeviceBody': '{name} wants to be added. Open the app and type its pairing code.',
    'notifChannelRequests': 'Requests from children',
    'notifChannelUpdates': 'App updates',
    'retry': 'Retry', 'signOut': 'Sign out', 'changeServer': 'Change server',
    'create': 'Create', 'send': 'Send', 'connect': 'Connect',
    'rename': 'Rename', 'delete': 'Delete', 'failedToLoad': 'Failed to load',
    'now': 'Now',
    'connectToServer': 'Connect to server',
    'findServerDesc': 'Find your ScreenGuard server on the local network.',
    'nearbyServers': 'Nearby servers', 'scan': 'Scan',
    'noServersFound': 'No servers found on this network.',
    'manualEntry': 'Manual entry', 'serverAddress': 'Server address',
    'serverAddressHint': '192.168.1.10 or https://host',
    'connectManually': 'Connect manually',
    'cannotReachAt': 'Cannot reach server at {url}',
    'cannotReachAddr': 'Cannot reach server. Check the address and port.',
    'useCloud': 'Use ScreenGuard Cloud',
    'cannotReachCloud': 'Cannot reach ScreenGuard Cloud. Check your internet connection.',
    'useCloudDesc': 'Sign in to your cloud account — no server address needed.',
    'orSelfHosted': 'Or connect to a self-hosted server',
    'signIn': 'Sign in', 'createAdmin': 'Create admin account',
    'createAdminDesc': 'Create administrator credentials for your server.',
    'signInDesc': 'Sign in to manage parental controls.',
    'username': 'Username', 'password': 'Password',
    'createAccount': 'Create account',
    'connectionError': 'Connection error. Please try again.',
    'noAnswerMaybeSaved': 'No answer from the server. Refresh to see whether the change was saved before trying again.',
    'newProfile': 'New profile', 'profileNameLabel': 'Name',
    'noProfilesYet': 'No profiles yet. Tap + to create one.',
    'locked': 'Locked', 'profileTitle': 'Profile',
    'devicesWaiting': '{n} device(s) waiting for approval',
    'devicesOnline': '{a}/{b} devices online',
    'usedNoLimit': '{u} used · no limit',
    'usedWithLimit': '{u} used · {r} left of {l}',
    'today': 'Today', 'noLimit': 'No limit',
    'adjust': 'Adjust', 'reset': 'Reset', 'apply': 'Apply',
    'lockNow': 'Lock now',
    'lockNowConfirmTitle': 'Lock now?',
    'lockNowConfirmBody': "This will zero out today's remaining screen time.",
    'unlock': 'Unlock',
    'unlockConfirmTitle': 'Unlock screen time?',
    'unlockConfirmBody': 'Restore today’s normal time limit?',
    'message': 'Message', 'sendMessage': 'Send message',
    'messageToUser': 'Message to user…',
    'messageSent': 'Message sent', 'timeAdjusted': 'Time adjusted',
    'screenTimeLocked': 'Screen time locked',
    'screenTimeUnlocked': 'Screen time unlocked',
    'usedOf': '{u} used', 'usedOfLimit': '{u} used of {l}',
    'timeAdjustmentLabel': '{a} adjustment',
    'limitsSaved': 'Limits saved', 'scheduleSaved': 'Schedule saved',
    'languageSaved': 'Language saved',
    'notifLanguage': 'Notification language',
    'keepTasksRunning': 'Keep apps and tasks running while locked',
    'keepTasksRunningHint': 'Keeps the login screen locked without ending the session.',
    'graceMinutesLabel': 'Grace period before logout',
    'graceMinutesHint': "After locking, the session is forcibly terminated after this many minutes. Set to 0 for immediate logout.",
    'graceMinutesSaved': 'Grace period saved',
    'lockBehaviorSaved': 'Lock behavior saved',
    'linkedAccounts': 'Linked accounts',
    'renameProfile': 'Rename profile',
    'deleteProfileTitle': 'Delete profile?',
    'deleteProfileBody': 'This will permanently delete the profile and all its settings.',
    'dailyLimits': 'Daily limits',
    'dailyLimitsDesc': 'Max screen time per day. Leave blank for no limit.',
    'saveLimits': 'Save limits',
    'noLimitShort': 'No limit', 'blocked': 'Blocked',
    'block': 'Block', 'clear': 'Clear', 'addLimit': 'Add limit',
    'timeWindows': 'Allowed time windows',
    'timeWindowsDesc': 'Screen time is only allowed during these windows.',
    'noWindows': 'No windows set — all hours allowed.',
    'addWindow': 'Add window', 'saveWindows': 'Save windows',
    'addTimeWindow': 'Add time window', 'editTimeWindow': 'Edit time window',
    'dayLabel': 'Day', 'start': 'Start', 'end': 'End',
    'chartUsage': 'Usage',
    'noDevicesYet': 'No devices registered yet',
    'noDevicesDesc': 'Install the agent on a managed computer to get started.',
    'userCount': '{n} user(s)',
    'statusPending': 'Pending', 'statusRemoving': 'Removing',
    'statusDisabled': 'Disabled', 'statusOnline': 'Online', 'statusOffline': 'Offline',
    'deviceTitle': 'Device',
    'waitingApproval': 'Waiting for approval',
    'pairingCode': 'Pairing code', 'acceptDevice': 'Accept device',
    'managedUsers': 'Managed users', 'noUsersYet': 'No users discovered yet.',
    'renameDevice': 'Rename device',
    'deleteDeviceTitle': 'Delete device?',
    'deleteDeviceBody': 'The device will be unlinked the next time it connects.',
    'forceRemoveTitle': 'Force remove?',
    'forceRemoveBody': 'The device record will be permanently deleted from the server immediately.',
    'forceRemoveMenu': 'Force remove',
    'userLinked': 'User linked', 'userUnlinked': 'User unlinked',
    'deviceAccepted': 'Device accepted', 'deletionCancelled': 'Deletion cancelled',
    'unmanaged': 'Unmanaged', 'undoDeletion': 'Undo deletion',
    'copiedToClipboard': 'Copied to clipboard',
    'lastSeen': 'Last seen', 'timezone': 'Timezone',
    'agentVersion': 'Version', 'machineId': 'Machine ID', 'copyId': 'Copy ID',
    'statusPendingApproval': 'Pending approval', 'statusPendingRemoval': 'Pending removal',
    'recentLogs': 'Recent logs', 'loadLogs': 'Load logs', 'refreshLogs': 'Refresh',
    'agentOfflineLogs': 'Agent is offline — connect it to load logs',
    'logsEmpty': 'No log lines returned',
    'showAgentLogs': 'Show agent logs',
    'showAgentLogsHint': 'Show or hide the logs section on each agent\'s detail page',
    'updateAvailable': 'update available',
    'updateAgent': 'Update agent',
    'updateAgentTitle': 'Update agent?',
    'updateAgentBody': 'The agent will download and install the latest version, then restart. It will be briefly offline.',
    'updateTriggered': 'Update triggered — agent will restart shortly.',
    'never': 'never', 'justNow': 'just now',
    'minutesAgo': '{n}m ago', 'hoursAgo': '{n}h ago', 'daysAgo': '{n}d ago',
    'day0': 'Mon', 'day1': 'Tue', 'day2': 'Wed', 'day3': 'Thu',
    'day4': 'Fri', 'day5': 'Sat', 'day6': 'Sun',
    'dayFull0': 'Monday', 'dayFull1': 'Tuesday', 'dayFull2': 'Wednesday',
    'dayFull3': 'Thursday', 'dayFull4': 'Friday', 'dayFull5': 'Saturday', 'dayFull6': 'Sunday',
    'dayLetter0': 'M', 'dayLetter1': 'T', 'dayLetter2': 'W', 'dayLetter3': 'T',
    'dayLetter4': 'F', 'dayLetter5': 'S', 'dayLetter6': 'S',
    'settingsTitle': 'Settings', 'appearance': 'Appearance', 'theme': 'Theme',
    'themeSystem': 'System', 'themeLight': 'Light', 'themeDark': 'Dark',
    'language': 'Language', 'appLanguage': 'App language',
    'languageAuto': 'System (auto)', 'account': 'Account',
    'about': 'About', 'aboutTitle': 'About ScreenGuard',
    'appDescription': 'Parental control software for managing screen time and device usage.',
    'author': 'Author', 'version': 'Version',
    'sourceCode': 'Source code', 'licenses': 'Licenses',
    'adminTimezone': 'Admin timezone',
    'selectTimezone': 'Select timezone',
    'search': 'Search...',
    'notSet': 'Not set',
    'webFilter': 'Web filter',
    'webFilterAvailable': 'available',
    'webFilterUnavailable': 'unavailable (install nftables)',
    'blockedSites': 'Blocked sites',
    'noBlockedSites': 'No sites configured.',
    'addSite': 'Add site',
    'domainHint': 'youtube.com',
    'domainAdded': 'Domain added.',
    'domainDeleted': 'Domain removed.',
    'confirmRemoveDomain': 'Remove this domain from the blocklist?',
    'enterPairingCode': 'Enter the pairing code',
    'enterPairingCodeHint': 'Type the code shown on the computer.',
    'wrongPairingCode': 'Wrong code. {n} attempts left.',
    'pairingCodeExpired': 'Too many wrong codes. The computer will show a new one.',
    'deviceNotWaiting': 'This computer isn\'t waiting for approval right now. Make sure it\'s on and the installer is showing a code.',
    'lock': 'Lock',
    'lockToday': 'Lock for today',
    'lockTodayDesc': 'Unlocks by itself at midnight.',
    'lockUntilUnlocked': 'Lock until I unlock',
    'lockUntilUnlockedDesc': 'Stays locked, also on the next days.',
    'lockKeepsTime': 'Their remaining time is kept and comes back when you unlock.',
    'lockedUntilMidnight': 'Locked until midnight',
    'lockedUntilUnlocked': 'Locked until you unlock',
    'restoreTime': 'Restore time',
    'adjustTimeTitle': 'Adjust today\'s time',
    'addTime': 'Add',
    'removeTime': 'Remove',
    'hoursShort': 'Hours',
    'minutesShort': 'Min',
    'moreSettings': 'More settings',
    'moreSettingsDesc': 'Lock behaviour, notification language, linked accounts',
    'updateAvailableLong': 'A newer version is available.',
    'updateNeedsOnline': 'Update available. Turn the computer on to install it.',
    'updateNow': 'Update',
    'allow': 'Allow',
    'allowed': 'Allowed',
    'keepBlocked': 'Keep blocked',
    'siteRemove': 'Remove from the list',
    'siteRemoved': '{site} removed',
    'siteInvalid': 'That doesn\'t look like a web address (e.g. tiktok.com).',
    'sitesBlockedHint': 'Blocked on this child\'s computers',
    'sitesAllowedHint': 'Kept on the list, not blocked',
    'sitesEmptyBlocked': 'Nothing blocked yet',
    'boardMoved': '{app} → {group}',
    'undo': 'Undo',
    'boardError': 'Couldn\'t save — try again.',
    'newGroupName': 'New group',
    'groupGames': 'Games',
    'groupBrowsers': 'Web browsers',
    'updateAvailableTitle': 'New version available',
    'updateAvailableBody': 'ScreenGuard {version} is available (you have {current}). Download it, then open the downloaded file and tap Update.',
    'updateAvailableShort': 'Version {version} is available',
    'updateDownload': 'Download',
    'updateDownloadHint': 'Open the downloaded file and tap Update.',
    'updateLater': 'Later',
    'checkUpdates': 'Check for updates',
    'checkUpdatesHint': 'Once a day, asks GitHub whether a new version of this app is out.',
    'groupTools': 'Tools',
    'groupSystem': 'System',
    'blockNewApps': 'Block new apps',
    'blockNewConfirmEmpty': 'No app has been used on this profile yet, so every app the child opens will be blocked until you allow it. Turn on anyway?',
    'blockedNewHere': 'New apps land here.',
    'newBadge': 'new',
    'newAppsBlocked': 'New apps blocked ({n})',
    'childTriedApp': '{child} tried to open {app}',
    'blockNewOn': 'New apps will be blocked. Apps already used stay as they are.',
    'blockNewOff': 'New apps are no longer blocked.',
    'usedOfToday': '{used} of {limit} today',
    'usedToday': '{used} today',
    'blockedToday': 'Blocked today',
    'extraToday': 'Extra time today',
    'webPages': 'Web pages',
    'apps': 'Apps',
    'appsOf': 'Apps · {name}',
    'appsCount': 'Apps: {n}',
    'appsBlockedCount': 'Blocked: {n}',
    'appsLimitedCount': 'With limits: {n}',
    'newCount': 'New: {n}',
    'newAppsAreBlocked': 'new apps blocked',
    'appsHint': 'Tap an app to block it, allow it or give it a time limit. Long-press to drag it to another box.',
    'appsAllowedHint': 'No limit of their own',
    'appsEmptyBlocked': 'Nothing blocked yet',
    'appsEmptyGroup': 'No apps in this group',
    'appsEmptyAllowed': 'Every app is in a box above',
    'appsNoneYet': 'No apps seen yet. They appear here once the child uses them.',
    'appsUnsupported': 'This server does not manage apps yet. Update the ScreenGuard server to use it.',
    'allowNoLimit': 'Allow without limit',
    'moveToGroup': 'Limit with {group}',
    'newGroup': 'New group',
    'newGroupEllipsis': 'New group with its own limit…',
    'nowIn': 'Now: {group}',
    'blockNewHintOn': 'Apps the child opens for the first time stay blocked until you allow them. Apps in Tools and System open without asking.',
    'blockNewHintOff': 'New apps can be used right away.',
    'deleteGroupTitle': 'Delete “{group}”?',
    'deleteGroupBody': 'Its apps are allowed again without this limit.',
    'groupLimitsDesc': 'Time for all apps of this group together, per day. It also counts toward the screen time limit.',
    'sitesHint': 'Tap a site to block or allow it. Blocking a site blocks its subdomains too.',
    'sitesEmptyAllowed': 'Sites you allow again stay listed here',
    'webPagesOf': 'Web pages · {name}',
    'sitesBlockedCount': 'Blocked: {n}',
    'sitesAllowedCount': 'Allowed: {n}',
    'daysLabel': 'Days',
    'everyDay': 'Every day',
  };

  static const _pl = <String, String>{
    'profiles': 'Profile', 'devices': 'Urządzenia', 'settings': 'Ustawienia',
    'cancel': 'Anuluj', 'save': 'Zapisz', 'confirm': 'Potwierdź',
    'errOffline': 'Brak połączenia z serwerem. Sprawdź połączenie sieciowe telefonu.',
    'errTimeout': 'Serwer nie odpowiedział na czas. Spróbuj ponownie.',
    'errServer': 'Serwer napotkał problem. Spróbuj później.',
    'errUnexpected': 'Coś poszło nie tak.',
    'details': 'Szczegóły',
    'hideDetails': 'Ukryj szczegóły',
    'insecureHttp': 'To połączenie nie jest szyfrowane (http). Używaj go tylko w sieci domowej.',
    'refresh': 'Odśwież',
    'previousWeek': 'Poprzedni tydzień',
    'nextWeek': 'Następny tydzień',
    'editWindow': 'Edytuj przedział czasu',
    'deleteWindow': 'Usuń przedział czasu',
    'windowEndBeforeStart': 'Koniec musi być później niż początek. „Do północy” to 23:59.',
    'timeRequestsTitle': 'Prośby o więcej czasu',
    'asksMoreComputer': '{child} prosi o {n} min więcej przy komputerze',
    'asksMoreGroup': '{child} prosi o {n} min więcej: {group}',
    'addRequestedTime': 'Dodaj czas',
    'givePass': 'Daj przepustkę',
    'sayNo': 'Nie',
    'requestAdded': 'Dodano {n} min.',
    'allowedUntil': 'Dozwolone dziś do {time}.',
    'passGiven': 'Przepustka przyznana: {n} min bez limitów.',
    'requestDeclined': 'Prośba odrzucona.',
    'requestGone': 'Na tę prośbę już odpowiedziano albo wygasła.',
    'requestGroupNoTime': 'Ta grupa nie ma dziś limitu czasu, więc nie ma czego dodać. Daj przepustkę albo odmów.',
    'notifications': 'Powiadomienia',
    'notificationsHint': 'Eksperymentalne. Mniej więcej co 15 minut pyta serwer o prośby dzieci i nowe urządzenia. Gdy telefon nie jest używany, Android może pytać rzadziej.',
    'whatsNewTitle': 'Co nowego',
    'whatsNewText': 'Powiadomienia (eksperymentalne): aplikacja informuje, gdy dziecko prosi o więcej czasu lub o aplikację oraz gdy nowy komputer czeka na zatwierdzenie.\n\nSprawdza serwer mniej więcej co 15 minut, czasem znacznie rzadziej, i tylko gdy ma z nim połączenie. Można to wyłączyć w Ustawieniach.\n\nNa prośby o więcej czasu można teraz odpowiadać tutaj (własny serwer w wersji 0.10.36 lub nowszej).',
    'notifTimeTitle': 'Prośba o więcej czasu',
    'notifAppTitle': 'Aplikacja czeka na Twoją decyzję',
    'notifDeviceTitle': 'Nowe urządzenie czeka na zatwierdzenie',
    'notifDeviceBody': '{name} chce zostać dodane. Otwórz aplikację i wpisz kod parowania.',
    'notifChannelRequests': 'Prośby dzieci',
    'notifChannelUpdates': 'Aktualizacje aplikacji',
    'retry': 'Ponów', 'signOut': 'Wyloguj', 'changeServer': 'Zmień serwer',
    'create': 'Utwórz', 'send': 'Wyślij', 'connect': 'Połącz',
    'rename': 'Zmień nazwę', 'delete': 'Usuń', 'failedToLoad': 'Błąd ładowania',
    'now': 'Teraz',
    'connectToServer': 'Połącz z serwerem',
    'findServerDesc': 'Znajdź serwer ScreenGuard w sieci lokalnej.',
    'nearbyServers': 'Serwery w pobliżu', 'scan': 'Skanuj',
    'noServersFound': 'Nie znaleziono serwerów w tej sieci.',
    'manualEntry': 'Ręczne wprowadzanie', 'serverAddress': 'Adres serwera',
    'serverAddressHint': '192.168.1.10 lub https://host',
    'connectManually': 'Połącz ręcznie',
    'cannotReachAt': 'Nie można połączyć z serwerem {url}',
    'cannotReachAddr': 'Nie można połączyć z serwerem. Sprawdź adres i port.',
    'useCloud': 'Użyj ScreenGuard Cloud',
    'cannotReachCloud': 'Nie można połączyć z ScreenGuard Cloud. Sprawdź połączenie z internetem.',
    'useCloudDesc': 'Zaloguj się na konto w chmurze — bez podawania adresu serwera.',
    'orSelfHosted': 'Albo połącz z własnym serwerem',
    'signIn': 'Zaloguj się', 'createAdmin': 'Utwórz konto administratora',
    'createAdminDesc': 'Utwórz dane logowania administratora dla serwera.',
    'signInDesc': 'Zaloguj się, aby zarządzać kontrolą rodzicielską.',
    'username': 'Nazwa użytkownika', 'password': 'Hasło',
    'createAccount': 'Utwórz konto',
    'connectionError': 'Błąd połączenia. Spróbuj ponownie.',
    'noAnswerMaybeSaved': 'Brak odpowiedzi serwera. Odśwież, aby sprawdzić, czy zmiana została zapisana, zanim spróbujesz ponownie.',
    'newProfile': 'Nowy profil', 'profileNameLabel': 'Nazwa',
    'noProfilesYet': 'Brak profili. Naciśnij +, aby utworzyć.',
    'locked': 'Zablokowany', 'profileTitle': 'Profil',
    'devicesWaiting': '{n} urządzenie(a) oczekuje na zatwierdzenie',
    'devicesOnline': '{a}/{b} urządzeń online',
    'usedNoLimit': '{u} użyto · bez limitu',
    'usedWithLimit': '{u} użyto · {r} pozostało z {l}',
    'today': 'Dziś', 'noLimit': 'Bez limitu',
    'adjust': 'Dostosuj', 'reset': 'Resetuj', 'apply': 'Zastosuj',
    'lockNow': 'Zablokuj teraz',
    'lockNowConfirmTitle': 'Zablokować teraz?',
    'lockNowConfirmBody': 'Spowoduje to wyzerowanie dzisiejszego pozostałego czasu ekranu.',
    'unlock': 'Odblokuj',
    'unlockConfirmTitle': 'Odblokować czas ekranu?',
    'unlockConfirmBody': 'Przywrócić normalny limit czasu na dziś?',
    'message': 'Wiadomość', 'sendMessage': 'Wyślij wiadomość',
    'messageToUser': 'Wiadomość do użytkownika…',
    'messageSent': 'Wiadomość wysłana', 'timeAdjusted': 'Czas dostosowany',
    'screenTimeLocked': 'Czas ekranu zablokowany',
    'screenTimeUnlocked': 'Czas ekranu odblokowany',
    'usedOf': 'użyto {u}', 'usedOfLimit': 'użyto {u} z {l}',
    'timeAdjustmentLabel': 'korekta {a}',
    'limitsSaved': 'Limity zapisane', 'scheduleSaved': 'Harmonogram zapisany',
    'languageSaved': 'Język zapisany',
    'notifLanguage': 'Język powiadomień',
    'keepTasksRunning': 'Pozostaw aplikacje i zadania uruchomione podczas blokady',
    'keepTasksRunningHint': 'Utrzymuje ekran logowania zablokowany bez kończenia sesji.',
    'graceMinutesLabel': 'Okres karencji przed wylogowaniem',
    'graceMinutesHint': 'Po zablokowaniu sesja zostanie przymusowo zakończona po upływie tej liczby minut. Ustaw 0 dla natychmiastowego wylogowania.',
    'graceMinutesSaved': 'Okres karencji zapisany',
    'lockBehaviorSaved': 'Sposób blokowania zapisany',
    'linkedAccounts': 'Powiązane konta',
    'renameProfile': 'Zmień nazwę profilu',
    'deleteProfileTitle': 'Usunąć profil?',
    'deleteProfileBody': 'Spowoduje to trwałe usunięcie profilu i wszystkich jego ustawień.',
    'dailyLimits': 'Dzienne limity',
    'dailyLimitsDesc': 'Maksymalny czas ekranu na dzień. Zostaw puste, aby bez limitu.',
    'saveLimits': 'Zapisz limity',
    'noLimitShort': 'Bez limitu', 'blocked': 'Zablokowany',
    'block': 'Blokuj', 'clear': 'Wyczyść', 'addLimit': 'Dodaj limit',
    'timeWindows': 'Dozwolone okna czasowe',
    'timeWindowsDesc': 'Czas ekranu dozwolony tylko w tych oknach.',
    'noWindows': 'Brak okien — wszystkie godziny dozwolone.',
    'addWindow': 'Dodaj okno', 'saveWindows': 'Zapisz okna',
    'addTimeWindow': 'Dodaj okno czasowe', 'editTimeWindow': 'Edytuj okno czasowe',
    'dayLabel': 'Dzień', 'start': 'Początek', 'end': 'Koniec',
    'chartUsage': 'Użycie',
    'noDevicesYet': 'Nie zarejestrowano żadnych urządzeń',
    'noDevicesDesc': 'Zainstaluj agenta na zarządzanym komputerze, aby rozpo-cząć.',
    'userCount': '{n} użytkownik(ów)',
    'statusPending': 'Oczekuje', 'statusRemoving': 'Usuwanie',
    'statusDisabled': 'Wyłączony', 'statusOnline': 'Online', 'statusOffline': 'Offline',
    'deviceTitle': 'Urządzenie',
    'waitingApproval': 'Oczekuje na zatwierdzenie',
    'pairingCode': 'Kod parowania', 'acceptDevice': 'Zaakceptuj urządzenie',
    'managedUsers': 'Zarządzani użytkownicy', 'noUsersYet': 'Nie wykryto żadnych użytkowników.',
    'renameDevice': 'Zmień nazwę urządzenia',
    'deleteDeviceTitle': 'Usunąć urządzenie?',
    'deleteDeviceBody': 'Urządzenie zostanie odłączone przy następnym połączeniu.',
    'forceRemoveTitle': 'Wymuszone usunięcie?',
    'forceRemoveBody': 'Rekord urządzenia zostanie natychmiast trwale usunięty z serwera.',
    'forceRemoveMenu': 'Usuń przymusowo',
    'userLinked': 'Użytkownik powiązany', 'userUnlinked': 'Użytkownik odpowiązany',
    'deviceAccepted': 'Urządzenie zaakceptowane', 'deletionCancelled': 'Usunięcie anulowane',
    'unmanaged': 'Niezarządzany', 'undoDeletion': 'Cofnij usunięcie',
    'copiedToClipboard': 'Skopiowano do schowka',
    'lastSeen': 'Ostatnio widziany', 'timezone': 'Strefa czasowa',
    'agentVersion': 'Wersja', 'machineId': 'ID maszyny', 'copyId': 'Kopiuj ID',
    'statusPendingApproval': 'Oczekuje na zatwierdzenie', 'statusPendingRemoval': 'Oczekuje na usunięcie',
    'recentLogs': 'Ostatnie logi', 'loadLogs': 'Załaduj logi', 'refreshLogs': 'Odśwież',
    'agentOfflineLogs': 'Agent jest offline — połącz go, aby załadować logi',
    'logsEmpty': 'Brak wierszy dziennika',
    'showAgentLogs': 'Pokaż logi agenta',
    'showAgentLogsHint': 'Pokaż lub ukryj sekcję logów na stronie szczegółów każdego agenta',
    'updateAvailable': 'dostępna aktualizacja',
    'updateAgent': 'Aktualizuj agenta',
    'updateAgentTitle': 'Zaktualizować agenta?',
    'updateAgentBody': 'Agent pobierze i zainstaluje najnowszą wersję, a następnie uruchomi się ponownie. Przez chwilę będzie niedostępny.',
    'updateTriggered': 'Aktualizacja uruchomiona — agent wkrótce się uruchomi ponownie.',
    'never': 'nigdy', 'justNow': 'przed chwilą',
    'minutesAgo': '{n} min temu', 'hoursAgo': '{n} h temu', 'daysAgo': '{n} dni temu',
    'day0': 'Pon', 'day1': 'Wt', 'day2': 'Śr', 'day3': 'Czw',
    'day4': 'Pt', 'day5': 'Sob', 'day6': 'Niedz',
    'dayFull0': 'Poniedziałek', 'dayFull1': 'Wtorek', 'dayFull2': 'Środa',
    'dayFull3': 'Czwartek', 'dayFull4': 'Piątek', 'dayFull5': 'Sobota', 'dayFull6': 'Niedziela',
    'dayLetter0': 'P', 'dayLetter1': 'W', 'dayLetter2': 'Ś', 'dayLetter3': 'C',
    'dayLetter4': 'P', 'dayLetter5': 'S', 'dayLetter6': 'N',
    'settingsTitle': 'Ustawienia', 'appearance': 'Wygląd', 'theme': 'Motyw',
    'themeSystem': 'Systemowy', 'themeLight': 'Jasny', 'themeDark': 'Ciemny',
    'language': 'Język', 'appLanguage': 'Język aplikacji',
    'languageAuto': 'Systemowy (auto)', 'account': 'Konto',
    'about': 'O aplikacji', 'aboutTitle': 'O ScreenGuard',
    'appDescription': 'Oprogramowanie do kontroli rodzicielskiej do zarządzania czasem ekranu i użytkowaniem urządzeń.',
    'author': 'Autor', 'version': 'Wersja',
    'sourceCode': 'Kod źródłowy', 'licenses': 'Licencje',
    'adminTimezone': 'Strefa czasowa administratora',
    'selectTimezone': 'Wybierz strefę czasową',
    'search': 'Szukaj...',
    'notSet': 'Nie ustawiono',
    'enterPairingCode': 'Wpisz kod parowania',
    'enterPairingCodeHint': 'Wpisz kod widoczny na komputerze.',
    'wrongPairingCode': 'Błędny kod. Pozostało prób: {n}.',
    'pairingCodeExpired': 'Zbyt wiele błędnych kodów. Komputer wyświetli nowy.',
    'deviceNotWaiting': 'Ten komputer nie czeka teraz na zatwierdzenie. Upewnij się, że jest włączony i instalator pokazuje kod.',
    'lock': 'Zablokuj',
    'lockToday': 'Zablokuj na dziś',
    'lockTodayDesc': 'Odblokuje się samo o północy.',
    'lockUntilUnlocked': 'Zablokuj do odblokowania',
    'lockUntilUnlockedDesc': 'Pozostaje zablokowane, także w kolejne dni.',
    'lockKeepsTime': 'Pozostały czas zostaje zachowany i wraca po odblokowaniu.',
    'lockedUntilMidnight': 'Zablokowane do północy',
    'lockedUntilUnlocked': 'Zablokowane do odblokowania',
    'restoreTime': 'Przywróć czas',
    'adjustTimeTitle': 'Zmień dzisiejszy czas',
    'addTime': 'Dodaj',
    'removeTime': 'Odejmij',
    'hoursShort': 'Godz.',
    'minutesShort': 'Min',
    'moreSettings': 'Więcej ustawień',
    'moreSettingsDesc': 'Zachowanie blokady, język powiadomień, powiązane konta',
    'updateAvailableLong': 'Dostępna jest nowsza wersja.',
    'updateNeedsOnline': 'Dostępna aktualizacja. Włącz komputer, aby ją zainstalować.',
    'updateNow': 'Aktualizuj',
    'allow': 'Dopuść',
    'allowed': 'Dozwolone',
    'keepBlocked': 'Zostaw zablokowaną',
    'siteRemove': 'Usuń z listy',
    'siteRemoved': 'Usunięto {site}',
    'siteInvalid': 'To nie wygląda na adres strony (np. tiktok.com).',
    'sitesBlockedHint': 'Blokowane na komputerach dziecka',
    'sitesAllowedHint': 'Na liście, ale nieblokowane',
    'sitesEmptyBlocked': 'Nic jeszcze nie jest zablokowane',
    'boardMoved': '{app} → {group}',
    'undo': 'Cofnij',
    'boardError': 'Nie udało się zapisać — spróbuj ponownie.',
    'newGroupName': 'Nowa grupa',
    'groupGames': 'Gry',
    'groupBrowsers': 'Przeglądarki',
    'updateAvailableTitle': 'Dostępna nowa wersja',
    'updateAvailableBody': 'Dostępny jest ScreenGuard {version} (masz {current}). Pobierz go, potem otwórz pobrany plik i stuknij Aktualizuj.',
    'updateAvailableShort': 'Dostępna jest wersja {version}',
    'updateDownload': 'Pobierz',
    'updateDownloadHint': 'Otwórz pobrany plik i stuknij Aktualizuj.',
    'updateLater': 'Później',
    'checkUpdates': 'Sprawdzaj aktualizacje',
    'checkUpdatesHint': 'Raz dziennie pyta GitHub, czy jest nowa wersja tej aplikacji.',
    'groupTools': 'Narzędzia',
    'groupSystem': 'System',
    'blockNewApps': 'Blokuj nowe aplikacje',
    'blockNewConfirmEmpty': 'Na tym profilu nie użyto jeszcze żadnej aplikacji, więc każda otwarta aplikacja będzie zablokowana, dopóki jej nie dopuścisz. Włączyć mimo to?',
    'blockedNewHere': 'Nowe aplikacje trafiają tutaj.',
    'newBadge': 'nowa',
    'newAppsBlocked': 'Zablokowane nowe aplikacje ({n})',
    'childTriedApp': '{child} próbował(a) otworzyć {app}',
    'blockNewOn': 'Nowe aplikacje będą blokowane. Już używane pozostają bez zmian.',
    'blockNewOff': 'Nowe aplikacje nie są już blokowane.',
    'usedOfToday': '{used} z {limit} dzisiaj',
    'usedToday': '{used} dzisiaj',
    'blockedToday': 'Zablokowane dzisiaj',
    'extraToday': 'Dodatkowy czas dzisiaj',
    'webPages': 'Strony internetowe',
    'apps': 'Aplikacje',
    'appsOf': 'Aplikacje · {name}',
    'appsCount': 'Aplikacje: {n}',
    'appsBlockedCount': 'Zablokowane: {n}',
    'appsLimitedCount': 'Z limitem: {n}',
    'newCount': 'Nowe: {n}',
    'newAppsAreBlocked': 'nowe aplikacje blokowane',
    'appsHint': 'Dotknij aplikacji, aby ją zablokować, dopuścić lub dać jej limit czasu. Przytrzymaj, aby przeciągnąć ją do innego pola.',
    'appsAllowedHint': 'Bez własnego limitu',
    'appsEmptyBlocked': 'Nic jeszcze nie jest zablokowane',
    'appsEmptyGroup': 'Brak aplikacji w tej grupie',
    'appsEmptyAllowed': 'Każda aplikacja jest w polu powyżej',
    'appsNoneYet': 'Nie widziano jeszcze aplikacji. Pojawią się, gdy dziecko ich użyje.',
    'appsUnsupported': 'Ten serwer nie zarządza jeszcze aplikacjami. Zaktualizuj serwer ScreenGuard.',
    'allowNoLimit': 'Dopuść bez limitu',
    'moveToGroup': 'Limituj w grupie {group}',
    'newGroup': 'Nowa grupa',
    'newGroupEllipsis': 'Nowa grupa z własnym limitem…',
    'nowIn': 'Teraz: {group}',
    'blockNewHintOn': 'Aplikacje otwierane przez dziecko po raz pierwszy pozostają zablokowane, dopóki ich nie dopuścisz. Aplikacje z grup Narzędzia i System uruchamiają się bez pytania.',
    'blockNewHintOff': 'Nowych aplikacji można używać od razu.',
    'deleteGroupTitle': 'Usunąć „{group}”?',
    'deleteGroupBody': 'Jej aplikacje będą znów dozwolone bez tego limitu.',
    'groupLimitsDesc': 'Czas dla wszystkich aplikacji tej grupy razem, na dzień. Liczy się też do limitu czasu ekranu.',
    'sitesHint': 'Dotknij strony, aby ją zablokować lub dopuścić. Blokada strony obejmuje też jej subdomeny.',
    'sitesEmptyAllowed': 'Strony ponownie dopuszczone zostają tutaj na liście',
    'webPagesOf': 'Strony internetowe · {name}',
    'sitesBlockedCount': 'Zablokowane: {n}',
    'sitesAllowedCount': 'Dozwolone: {n}',
    'daysLabel': 'Dni',
    'everyDay': 'Codziennie',
  };

  static const _es = <String, String>{
    'profiles': 'Perfiles', 'devices': 'Dispositivos', 'settings': 'Configuración',
    'cancel': 'Cancelar', 'save': 'Guardar', 'confirm': 'Confirmar',
    'errOffline': 'No se puede conectar con el servidor. Comprueba la conexión de red del teléfono.',
    'errTimeout': 'El servidor no respondió a tiempo. Inténtalo de nuevo.',
    'errServer': 'El servidor tuvo un problema. Inténtalo más tarde.',
    'errUnexpected': 'Algo salió mal.',
    'details': 'Detalles',
    'hideDetails': 'Ocultar detalles',
    'insecureHttp': 'Esta conexión no está cifrada (http). Úsala solo en tu red doméstica.',
    'refresh': 'Actualizar',
    'previousWeek': 'Semana anterior',
    'nextWeek': 'Semana siguiente',
    'editWindow': 'Editar franja horaria',
    'deleteWindow': 'Eliminar franja horaria',
    'windowEndBeforeStart': 'El final debe ser posterior al inicio. Para «hasta medianoche», usa 23:59.',
    'timeRequestsTitle': 'Peticiones de más tiempo',
    'asksMoreComputer': '{child} pide {n} minutos más de ordenador',
    'asksMoreGroup': '{child} pide {n} minutos más de {group}',
    'addRequestedTime': 'Añadir tiempo',
    'givePass': 'Dar un pase',
    'sayNo': 'No',
    'requestAdded': 'Se han añadido {n} minutos.',
    'allowedUntil': 'Permitido hoy hasta las {time}.',
    'passGiven': 'Pase concedido: {n} min sin límites.',
    'requestDeclined': 'Petición rechazada.',
    'requestGone': 'Esta petición ya se respondió o ha caducado.',
    'requestGroupNoTime': 'Ese grupo no tiene límite de tiempo hoy, así que no hay nada que añadir. Da un pase o di que no.',
    'notifications': 'Notificaciones',
    'notificationsHint': 'Experimental. Más o menos cada 15 minutos pregunta al servidor por peticiones de los niños y dispositivos nuevos. Android puede preguntar menos a menudo si el teléfono no se usa.',
    'whatsNewTitle': 'Novedades',
    'whatsNewText': 'Notificaciones (experimentales): la aplicación avisa cuando tu hijo pide más tiempo o una aplicación, y cuando un equipo nuevo espera aprobación.\n\nConsulta tu servidor más o menos cada 15 minutos, a veces mucho más tarde, y solo cuando puede conectar con él. Se puede desactivar en Ajustes.\n\nAhora también puedes responder aquí a las peticiones de más tiempo (servidor propio 0.10.36 o posterior).',
    'notifTimeTitle': 'Petición de más tiempo',
    'notifAppTitle': 'Una app espera tu respuesta',
    'notifDeviceTitle': 'Dispositivo nuevo esperando aprobación',
    'notifDeviceBody': '{name} quiere añadirse. Abre la app y escribe su código de emparejamiento.',
    'notifChannelRequests': 'Peticiones de los niños',
    'notifChannelUpdates': 'Actualizaciones de la app',
    'retry': 'Reintentar', 'signOut': 'Cerrar sesión', 'changeServer': 'Cambiar servidor',
    'create': 'Crear', 'send': 'Enviar', 'connect': 'Conectar',
    'rename': 'Renombrar', 'delete': 'Eliminar', 'failedToLoad': 'Error al cargar',
    'now': 'Ahora',
    'connectToServer': 'Conectar al servidor',
    'findServerDesc': 'Encuentra tu servidor ScreenGuard en la red local.',
    'nearbyServers': 'Servidores cercanos', 'scan': 'Escanear',
    'noServersFound': 'No se encontraron servidores en esta red.',
    'manualEntry': 'Entrada manual', 'serverAddress': 'Dirección del servidor',
    'serverAddressHint': '192.168.1.10 o https://host',
    'connectManually': 'Conectar manualmente',
    'cannotReachAt': 'No se puede conectar al servidor en {url}',
    'cannotReachAddr': 'No se puede conectar al servidor. Verifica la dirección y el puerto.',
    'useCloud': 'Usar ScreenGuard Cloud',
    'cannotReachCloud': 'No se puede conectar a ScreenGuard Cloud. Verifica tu conexión a internet.',
    'useCloudDesc': 'Inicia sesión en tu cuenta en la nube: no necesitas la dirección del servidor.',
    'orSelfHosted': 'O conéctate a un servidor autoalojado',
    'signIn': 'Iniciar sesión', 'createAdmin': 'Crear cuenta de administrador',
    'createAdminDesc': 'Crea credenciales de administrador para tu servidor.',
    'signInDesc': 'Inicia sesión para gestionar el control parental.',
    'username': 'Usuario', 'password': 'Contraseña',
    'createAccount': 'Crear cuenta',
    'connectionError': 'Error de conexión. Inténtalo de nuevo.',
    'noAnswerMaybeSaved': 'El servidor no respondió. Actualiza para comprobar si el cambio se guardó antes de volver a intentarlo.',
    'newProfile': 'Nuevo perfil', 'profileNameLabel': 'Nombre',
    'noProfilesYet': 'Sin perfiles. Toca + para crear uno.',
    'locked': 'Bloqueado', 'profileTitle': 'Perfil',
    'devicesWaiting': '{n} dispositivo(s) esperando aprobación',
    'devicesOnline': '{a}/{b} dispositivos en línea',
    'usedNoLimit': '{u} usado · sin límite',
    'usedWithLimit': '{u} usado · {r} restante de {l}',
    'today': 'Hoy', 'noLimit': 'Sin límite',
    'adjust': 'Ajustar', 'reset': 'Restablecer', 'apply': 'Aplicar',
    'lockNow': 'Bloquear ahora',
    'lockNowConfirmTitle': '¿Bloquear ahora?',
    'lockNowConfirmBody': 'Esto pondrá a cero el tiempo de pantalla restante de hoy.',
    'unlock': 'Desbloquear',
    'unlockConfirmTitle': '¿Desbloquear el tiempo de pantalla?',
    'unlockConfirmBody': '¿Restaurar el límite de tiempo normal de hoy?',
    'message': 'Mensaje', 'sendMessage': 'Enviar mensaje',
    'messageToUser': 'Mensaje al usuario…',
    'messageSent': 'Mensaje enviado', 'timeAdjusted': 'Tiempo ajustado',
    'screenTimeLocked': 'Tiempo de pantalla bloqueado',
    'screenTimeUnlocked': 'Tiempo de pantalla desbloqueado',
    'usedOf': '{u} usado', 'usedOfLimit': '{u} usado de {l}',
    'timeAdjustmentLabel': 'ajuste {a}',
    'limitsSaved': 'Límites guardados', 'scheduleSaved': 'Horario guardado',
    'languageSaved': 'Idioma guardado',
    'notifLanguage': 'Idioma de notificaciones',
    'keepTasksRunning': 'Mantener las aplicaciones y tareas en ejecución mientras está bloqueado',
    'keepTasksRunningHint': 'Mantiene bloqueada la pantalla de inicio de sesión sin finalizar la sesión.',
    'lockBehaviorSaved': 'Comportamiento del bloqueo guardado',
    'linkedAccounts': 'Cuentas vinculadas',
    'renameProfile': 'Renombrar perfil',
    'deleteProfileTitle': '¿Eliminar perfil?',
    'deleteProfileBody': 'Esto eliminará permanentemente el perfil y toda su configuración.',
    'dailyLimits': 'Límites diarios',
    'dailyLimitsDesc': 'Tiempo máximo de pantalla por día. Deja en blanco para sin límite.',
    'saveLimits': 'Guardar límites',
    'noLimitShort': 'Sin límite', 'blocked': 'Bloqueado',
    'block': 'Bloquear', 'clear': 'Borrar', 'addLimit': 'Agregar límite',
    'timeWindows': 'Ventanas de tiempo permitidas',
    'timeWindowsDesc': 'El tiempo de pantalla solo se permite en estas ventanas.',
    'noWindows': 'Sin ventanas — todas las horas permitidas.',
    'addWindow': 'Agregar ventana', 'saveWindows': 'Guardar ventanas',
    'addTimeWindow': 'Agregar ventana de tiempo', 'editTimeWindow': 'Editar ventana de tiempo',
    'dayLabel': 'Día', 'start': 'Inicio', 'end': 'Fin',
    'chartUsage': 'Uso',
    'noDevicesYet': 'No hay dispositivos registrados',
    'noDevicesDesc': 'Instala el agente en un ordenador gestionado para empezar.',
    'userCount': '{n} usuario(s)',
    'statusPending': 'Pendiente', 'statusRemoving': 'Eliminando',
    'statusDisabled': 'Desactivado', 'statusOnline': 'En línea', 'statusOffline': 'Sin conexión',
    'deviceTitle': 'Dispositivo',
    'waitingApproval': 'Esperando aprobación',
    'pairingCode': 'Código de emparejamiento', 'acceptDevice': 'Aceptar dispositivo',
    'managedUsers': 'Usuarios gestionados', 'noUsersYet': 'No se han detectado usuarios aún.',
    'renameDevice': 'Renombrar dispositivo',
    'deleteDeviceTitle': '¿Eliminar dispositivo?',
    'deleteDeviceBody': 'El dispositivo se desvinculará la próxima vez que se conecte.',
    'forceRemoveTitle': '¿Eliminar por la fuerza?',
    'forceRemoveBody': 'El registro del dispositivo se eliminará permanentemente del servidor de inmediato.',
    'forceRemoveMenu': 'Eliminar forzosamente',
    'userLinked': 'Usuario vinculado', 'userUnlinked': 'Usuario desvinculado',
    'deviceAccepted': 'Dispositivo aceptado', 'deletionCancelled': 'Eliminación cancelada',
    'unmanaged': 'No gestionado', 'undoDeletion': 'Deshacer eliminación',
    'copiedToClipboard': 'Copiado al portapapeles',
    'lastSeen': 'Última vez visto', 'timezone': 'Zona horaria',
    'agentVersion': 'Versión', 'machineId': 'ID de máquina', 'copyId': 'Copiar ID',
    'statusPendingApproval': 'Aprobación pendiente', 'statusPendingRemoval': 'Eliminación pendiente',
    'recentLogs': 'Registros recientes', 'loadLogs': 'Cargar registros', 'refreshLogs': 'Actualizar',
    'agentOfflineLogs': 'El agente está desconectado — conéctalo para cargar registros',
    'logsEmpty': 'No se devolvieron líneas de registro',
    'showAgentLogs': 'Mostrar registros del agente',
    'showAgentLogsHint': 'Muestra u oculta la sección de registros en la página de detalle de cada agente',
    'updateAvailable': 'actualización disponible',
    'updateAgent': 'Actualizar agente',
    'updateAgentTitle': '¿Actualizar agente?',
    'updateAgentBody': 'El agente descargará e instalará la última versión y luego se reiniciará. Estará brevemente fuera de línea.',
    'updateTriggered': 'Actualización iniciada — el agente se reiniciará en breve.',
    'never': 'nunca', 'justNow': 'ahora mismo',
    'minutesAgo': 'hace {n}m', 'hoursAgo': 'hace {n}h', 'daysAgo': 'hace {n}d',
    'day0': 'Lun', 'day1': 'Mar', 'day2': 'Mié', 'day3': 'Jue',
    'day4': 'Vie', 'day5': 'Sáb', 'day6': 'Dom',
    'dayFull0': 'Lunes', 'dayFull1': 'Martes', 'dayFull2': 'Miércoles',
    'dayFull3': 'Jueves', 'dayFull4': 'Viernes', 'dayFull5': 'Sábado', 'dayFull6': 'Domingo',
    'dayLetter0': 'L', 'dayLetter1': 'M', 'dayLetter2': 'X', 'dayLetter3': 'J',
    'dayLetter4': 'V', 'dayLetter5': 'S', 'dayLetter6': 'D',
    'settingsTitle': 'Configuración', 'appearance': 'Apariencia', 'theme': 'Tema',
    'themeSystem': 'Sistema', 'themeLight': 'Claro', 'themeDark': 'Oscuro',
    'language': 'Idioma', 'appLanguage': 'Idioma de la aplicación',
    'languageAuto': 'Sistema (auto)', 'account': 'Cuenta',
    'about': 'Acerca de', 'aboutTitle': 'Acerca de ScreenGuard',
    'appDescription': 'Software de control parental para gestionar el tiempo de pantalla y el uso de dispositivos.',
    'author': 'Autor', 'version': 'Versión',
    'sourceCode': 'Código fuente', 'licenses': 'Licencias',
    'adminTimezone': 'Zona horaria del administrador',
    'selectTimezone': 'Seleccionar zona horaria',
    'search': 'Buscar...',
    'notSet': 'No configurado',
    'enterPairingCode': 'Introduce el código de emparejamiento',
    'enterPairingCodeHint': 'Escribe el código que aparece en el ordenador.',
    'wrongPairingCode': 'Código incorrecto. Quedan {n} intentos.',
    'pairingCodeExpired': 'Demasiados códigos incorrectos. El ordenador mostrará uno nuevo.',
    'deviceNotWaiting': 'Este ordenador no está esperando aprobación ahora. Comprueba que está encendido y que el instalador muestra un código.',
    'lock': 'Bloquear',
    'lockToday': 'Bloquear por hoy',
    'lockTodayDesc': 'Se desbloquea solo a medianoche.',
    'lockUntilUnlocked': 'Bloquear hasta que lo desbloquee',
    'lockUntilUnlockedDesc': 'Sigue bloqueado, también los días siguientes.',
    'lockKeepsTime': 'El tiempo restante se conserva y vuelve al desbloquear.',
    'lockedUntilMidnight': 'Bloqueado hasta medianoche',
    'lockedUntilUnlocked': 'Bloqueado hasta que lo desbloquees',
    'restoreTime': 'Restaurar tiempo',
    'adjustTimeTitle': 'Ajustar el tiempo de hoy',
    'addTime': 'Añadir',
    'removeTime': 'Quitar',
    'hoursShort': 'Horas',
    'minutesShort': 'Min',
    'moreSettings': 'Más ajustes',
    'moreSettingsDesc': 'Comportamiento del bloqueo, idioma de avisos, cuentas vinculadas',
    'updateAvailableLong': 'Hay una versión más reciente.',
    'updateNeedsOnline': 'Actualización disponible. Enciende el ordenador para instalarla.',
    'updateNow': 'Actualizar',
    'allow': 'Permitir',
    'allowed': 'Permitidos',
    'keepBlocked': 'Mantener bloqueada',
    'siteRemove': 'Quitar de la lista',
    'siteRemoved': '{site} quitado',
    'siteInvalid': 'Eso no parece una dirección web (p. ej. tiktok.com).',
    'sitesBlockedHint': 'Bloqueados en los ordenadores del niño',
    'sitesAllowedHint': 'En la lista, sin bloquear',
    'sitesEmptyBlocked': 'Nada bloqueado todavía',
    'boardMoved': '{app} → {group}',
    'undo': 'Deshacer',
    'boardError': 'No se pudo guardar: inténtalo de nuevo.',
    'newGroupName': 'Grupo nuevo',
    'groupGames': 'Juegos',
    'groupBrowsers': 'Navegadores web',
    'updateAvailableTitle': 'Nueva versión disponible',
    'updateAvailableBody': 'ScreenGuard {version} está disponible (tienes {current}). Descárgala, abre el archivo descargado y toca Actualizar.',
    'updateAvailableShort': 'La versión {version} está disponible',
    'updateDownload': 'Descargar',
    'updateDownloadHint': 'Abre el archivo descargado y toca Actualizar.',
    'updateLater': 'Más tarde',
    'checkUpdates': 'Buscar actualizaciones',
    'checkUpdatesHint': 'Una vez al día pregunta a GitHub si hay una nueva versión de esta app.',
    'groupTools': 'Herramientas',
    'groupSystem': 'Sistema',
    'blockNewApps': 'Bloquear apps nuevas',
    'blockNewConfirmEmpty': 'Todavía no se ha usado ninguna app en este perfil, así que toda app que se abra quedará bloqueada hasta que la permitas. ¿Activar de todos modos?',
    'blockedNewHere': 'Las apps nuevas llegan aquí.',
    'newBadge': 'nueva',
    'newAppsBlocked': 'Apps nuevas bloqueadas ({n})',
    'childTriedApp': '{child} intentó abrir {app}',
    'blockNewOn': 'Las apps nuevas se bloquearán. Las ya usadas siguen igual.',
    'blockNewOff': 'Las apps nuevas ya no se bloquean.',
    'usedOfToday': '{used} de {limit} hoy',
    'usedToday': '{used} hoy',
    'blockedToday': 'Bloqueado hoy',
    'extraToday': 'Tiempo extra hoy',
    'webPages': 'Páginas web',
    'apps': 'Apps',
    'appsOf': 'Apps · {name}',
    'appsCount': 'Apps: {n}',
    'appsBlockedCount': 'Bloqueadas: {n}',
    'appsLimitedCount': 'Con límite: {n}',
    'newCount': 'Nuevas: {n}',
    'newAppsAreBlocked': 'apps nuevas bloqueadas',
    'appsHint': 'Toca una app para bloquearla, permitirla o ponerle un límite de tiempo. Mantén pulsado para arrastrarla a otra caja.',
    'appsAllowedHint': 'Sin límite propio',
    'appsEmptyBlocked': 'Nada bloqueado todavía',
    'appsEmptyGroup': 'No hay apps en este grupo',
    'appsEmptyAllowed': 'Todas las apps están en una caja de arriba',
    'appsNoneYet': 'Aún no se ha visto ninguna app. Aparecerán cuando el niño las use.',
    'appsUnsupported': 'Este servidor aún no gestiona apps. Actualiza el servidor ScreenGuard.',
    'allowNoLimit': 'Permitir sin límite',
    'moveToGroup': 'Limitar con {group}',
    'newGroup': 'Grupo nuevo',
    'newGroupEllipsis': 'Grupo nuevo con su propio límite…',
    'nowIn': 'Ahora: {group}',
    'blockNewHintOn': 'Las apps que el niño abre por primera vez quedan bloqueadas hasta que las permitas. Las apps de Herramientas y Sistema se abren sin preguntar.',
    'blockNewHintOff': 'Las apps nuevas se pueden usar enseguida.',
    'deleteGroupTitle': '¿Eliminar «{group}»?',
    'deleteGroupBody': 'Sus apps vuelven a estar permitidas sin este límite.',
    'groupLimitsDesc': 'Tiempo para todas las apps de este grupo juntas, por día. También cuenta para el límite de pantalla.',
    'sitesHint': 'Toca un sitio para bloquearlo o permitirlo. Bloquear un sitio bloquea también sus subdominios.',
    'sitesEmptyAllowed': 'Los sitios que vuelvas a permitir quedan aquí',
    'webPagesOf': 'Páginas web · {name}',
    'sitesBlockedCount': 'Bloqueados: {n}',
    'sitesAllowedCount': 'Permitidos: {n}',
    'daysLabel': 'Días',
    'everyDay': 'Todos los días',
  };

  static const _fr = <String, String>{
    'profiles': 'Profils', 'devices': 'Appareils', 'settings': 'Paramètres',
    'cancel': 'Annuler', 'save': 'Enregistrer', 'confirm': 'Confirmer',
    'errOffline': 'Impossible de joindre le serveur. Vérifiez la connexion réseau du téléphone.',
    'errTimeout': 'Le serveur n\'a pas répondu à temps. Réessayez.',
    'errServer': 'Le serveur a rencontré un problème. Réessayez plus tard.',
    'errUnexpected': 'Une erreur s\'est produite.',
    'details': 'Détails',
    'hideDetails': 'Masquer les détails',
    'insecureHttp': 'Cette connexion n\'est pas chiffrée (http). Utilisez-la uniquement sur votre réseau domestique.',
    'refresh': 'Actualiser',
    'previousWeek': 'Semaine précédente',
    'nextWeek': 'Semaine suivante',
    'editWindow': 'Modifier la plage horaire',
    'deleteWindow': 'Supprimer la plage horaire',
    'windowEndBeforeStart': 'La fin doit être après le début. Pour « jusqu’à minuit », utilisez 23:59.',
    'timeRequestsTitle': 'Demandes de temps',
    'asksMoreComputer': '{child} demande {n} minutes de plus sur l’ordinateur',
    'asksMoreGroup': '{child} demande {n} minutes de plus pour {group}',
    'addRequestedTime': 'Ajouter du temps',
    'givePass': 'Donner un laissez-passer',
    'sayNo': 'Non',
    'requestAdded': '{n} minutes ajoutées.',
    'allowedUntil': 'Autorisé aujourd’hui jusqu’à {time}.',
    'passGiven': 'Laissez-passer accordé : {n} min sans limites.',
    'requestDeclined': 'Demande refusée.',
    'requestGone': 'Cette demande a déjà reçu une réponse ou a expiré.',
    'requestGroupNoTime': 'Ce groupe n’a pas de limite de temps aujourd’hui, il n’y a donc rien à ajouter. Donnez un laissez-passer ou refusez.',
    'notifications': 'Notifications',
    'notificationsHint': 'Expérimental. Environ toutes les 15 minutes, demande au serveur s’il y a des demandes des enfants ou de nouveaux appareils. Android peut demander moins souvent quand le téléphone n’est pas utilisé.',
    'whatsNewTitle': 'Nouveautés',
    'whatsNewText': 'Notifications (expérimentales) : l’application vous prévient quand votre enfant demande plus de temps ou une application, et quand un nouvel ordinateur attend votre accord.\n\nElle interroge votre serveur environ toutes les 15 minutes, parfois bien plus tard, et seulement quand elle peut le joindre. Désactivable dans les Réglages.\n\nVous pouvez aussi répondre ici aux demandes de temps supplémentaire (serveur auto-hébergé 0.10.36 ou plus récent).',
    'notifTimeTitle': 'Demande de temps',
    'notifAppTitle': 'Une appli attend votre réponse',
    'notifDeviceTitle': 'Nouvel appareil en attente d’approbation',
    'notifDeviceBody': '{name} veut être ajouté. Ouvrez l’appli et saisissez son code d’appairage.',
    'notifChannelRequests': 'Demandes des enfants',
    'notifChannelUpdates': 'Mises à jour de l’appli',
    'retry': 'Réessayer', 'signOut': 'Se déconnecter', 'changeServer': 'Changer de serveur',
    'create': 'Créer', 'send': 'Envoyer', 'connect': 'Connecter',
    'rename': 'Renommer', 'delete': 'Supprimer', 'failedToLoad': 'Échec du chargement',
    'now': 'Maintenant',
    'connectToServer': 'Se connecter au serveur',
    'findServerDesc': 'Trouvez votre serveur ScreenGuard sur le réseau local.',
    'nearbyServers': 'Serveurs à proximité', 'scan': 'Scanner',
    'noServersFound': 'Aucun serveur trouvé sur ce réseau.',
    'manualEntry': 'Saisie manuelle', 'serverAddress': 'Adresse du serveur',
    'serverAddressHint': '192.168.1.10 ou https://hôte',
    'connectManually': 'Se connecter manuellement',
    'cannotReachAt': 'Impossible de joindre le serveur à {url}',
    'cannotReachAddr': "Impossible de joindre le serveur. Vérifiez l'adresse et le port.",
    'useCloud': 'Utiliser ScreenGuard Cloud',
    'cannotReachCloud': 'Impossible de joindre ScreenGuard Cloud. Vérifiez votre connexion internet.',
    'useCloudDesc': 'Connectez-vous à votre compte cloud — aucune adresse de serveur nécessaire.',
    'orSelfHosted': 'Ou connectez-vous à un serveur auto-hébergé',
    'signIn': 'Se connecter', 'createAdmin': 'Créer un compte administrateur',
    'createAdminDesc': 'Créez des identifiants administrateur pour votre serveur.',
    'signInDesc': 'Connectez-vous pour gérer le contrôle parental.',
    'username': "Nom d'utilisateur", 'password': 'Mot de passe',
    'createAccount': 'Créer un compte',
    'connectionError': 'Erreur de connexion. Veuillez réessayer.',
    'noAnswerMaybeSaved': "Le serveur n'a pas répondu. Actualisez pour vérifier si la modification a été enregistrée avant de réessayer.",
    'newProfile': 'Nouveau profil', 'profileNameLabel': 'Nom',
    'noProfilesYet': 'Aucun profil. Appuyez sur + pour en créer un.',
    'locked': 'Verrouillé', 'profileTitle': 'Profil',
    'devicesWaiting': "{n} appareil(s) en attente d'approbation",
    'devicesOnline': '{a}/{b} appareils en ligne',
    'usedNoLimit': '{u} utilisé · sans limite',
    'usedWithLimit': '{u} utilisé · {r} restant sur {l}',
    'today': "Aujourd'hui", 'noLimit': 'Sans limite',
    'adjust': 'Ajuster', 'reset': 'Réinitialiser', 'apply': 'Appliquer',
    'lockNow': 'Verrouiller maintenant',
    'lockNowConfirmTitle': 'Verrouiller maintenant ?',
    'lockNowConfirmBody': "Cela remettra à zéro le temps d'écran restant d'aujourd'hui.",
    'unlock': 'Débloquer',
    'unlockConfirmTitle': "Débloquer le temps d'écran ?",
    'unlockConfirmBody': "Restaurer la limite de temps normale d'aujourd'hui ?",
    'message': 'Message', 'sendMessage': 'Envoyer un message',
    'messageToUser': "Message à l'utilisateur…",
    'messageSent': 'Message envoyé', 'timeAdjusted': 'Temps ajusté',
    'screenTimeLocked': "Temps d'écran verrouillé",
    'screenTimeUnlocked': "Temps d'écran débloqué",
    'usedOf': '{u} utilisé', 'usedOfLimit': '{u} utilisé sur {l}',
    'timeAdjustmentLabel': 'ajustement {a}',
    'limitsSaved': 'Limites enregistrées', 'scheduleSaved': 'Programme enregistré',
    'languageSaved': 'Langue enregistrée',
    'notifLanguage': 'Langue des notifications',
    'keepTasksRunning': 'Laisser les applications et les tâches en cours pendant le verrouillage',
    'keepTasksRunningHint': 'Maintient l’écran de connexion verrouillé sans mettre fin à la session.',
    'lockBehaviorSaved': 'Comportement du verrouillage enregistré',
    'linkedAccounts': 'Comptes liés',
    'renameProfile': 'Renommer le profil',
    'deleteProfileTitle': 'Supprimer le profil ?',
    'deleteProfileBody': 'Cela supprimera définitivement le profil et tous ses paramètres.',
    'dailyLimits': 'Limites quotidiennes',
    'dailyLimitsDesc': "Temps d'écran maximum par jour. Laissez vide pour sans limite.",
    'saveLimits': 'Enregistrer les limites',
    'noLimitShort': 'Sans limite', 'blocked': 'Bloqué',
    'block': 'Bloquer', 'clear': 'Effacer', 'addLimit': 'Ajouter une limite',
    'timeWindows': 'Plages horaires autorisées',
    'timeWindowsDesc': "Le temps d'écran n'est autorisé que pendant ces plages.",
    'noWindows': 'Aucune plage définie — toutes les heures autorisées.',
    'addWindow': 'Ajouter une plage', 'saveWindows': 'Enregistrer les plages',
    'addTimeWindow': 'Ajouter une plage horaire', 'editTimeWindow': 'Modifier la plage horaire',
    'dayLabel': 'Jour', 'start': 'Début', 'end': 'Fin',
    'chartUsage': 'Utilisation',
    'noDevicesYet': 'Aucun appareil enregistré',
    'noDevicesDesc': "Installez l'agent sur un ordinateur géré pour commencer.",
    'userCount': '{n} utilisateur(s)',
    'statusPending': 'En attente', 'statusRemoving': 'Suppression',
    'statusDisabled': 'Désactivé', 'statusOnline': 'En ligne', 'statusOffline': 'Hors ligne',
    'deviceTitle': 'Appareil',
    'waitingApproval': "En attente d'approbation",
    'pairingCode': 'Code de jumelage', 'acceptDevice': "Accepter l'appareil",
    'managedUsers': 'Utilisateurs gérés', 'noUsersYet': 'Aucun utilisateur détecté.',
    'renameDevice': "Renommer l'appareil",
    'deleteDeviceTitle': "Supprimer l'appareil ?",
    'deleteDeviceBody': "L'appareil sera dissocié lors de sa prochaine connexion.",
    'forceRemoveTitle': 'Suppression forcée ?',
    'forceRemoveBody': "L'enregistrement de l'appareil sera immédiatement supprimé définitivement du serveur.",
    'forceRemoveMenu': 'Suppression forcée',
    'userLinked': 'Utilisateur lié', 'userUnlinked': 'Utilisateur dissocié',
    'deviceAccepted': 'Appareil accepté', 'deletionCancelled': 'Suppression annulée',
    'unmanaged': 'Non géré', 'undoDeletion': 'Annuler la suppression',
    'copiedToClipboard': 'Copié dans le presse-papiers',
    'lastSeen': 'Dernière connexion', 'timezone': 'Fuseau horaire',
    'agentVersion': 'Version', 'machineId': 'ID machine', 'copyId': "Copier l'ID",
    'statusPendingApproval': "Approbation en attente", 'statusPendingRemoval': "Suppression en attente",
    'recentLogs': 'Journaux récents', 'loadLogs': 'Charger les journaux', 'refreshLogs': 'Actualiser',
    'agentOfflineLogs': "L'agent est hors ligne — connectez-le pour charger les journaux",
    'logsEmpty': 'Aucune ligne de journal retournée',
    'showAgentLogs': "Afficher les journaux de l'agent",
    'showAgentLogsHint': "Affiche ou masque la section des journaux sur la page de détail de chaque agent",
    'updateAvailable': 'mise à jour disponible',
    'updateAgent': "Mettre à jour l'agent",
    'updateAgentTitle': "Mettre à jour l'agent ?",
    'updateAgentBody': "L'agent téléchargera et installera la dernière version, puis redémarrera. Il sera brièvement hors ligne.",
    'updateTriggered': "Mise à jour déclenchée — l'agent redémarrera sous peu.",
    'never': 'jamais', 'justNow': "à l'instant",
    'minutesAgo': 'il y a {n}m', 'hoursAgo': 'il y a {n}h', 'daysAgo': 'il y a {n}j',
    'day0': 'Lun', 'day1': 'Mar', 'day2': 'Mer', 'day3': 'Jeu',
    'day4': 'Ven', 'day5': 'Sam', 'day6': 'Dim',
    'dayFull0': 'Lundi', 'dayFull1': 'Mardi', 'dayFull2': 'Mercredi',
    'dayFull3': 'Jeudi', 'dayFull4': 'Vendredi', 'dayFull5': 'Samedi', 'dayFull6': 'Dimanche',
    'dayLetter0': 'L', 'dayLetter1': 'M', 'dayLetter2': 'M', 'dayLetter3': 'J',
    'dayLetter4': 'V', 'dayLetter5': 'S', 'dayLetter6': 'D',
    'settingsTitle': 'Paramètres', 'appearance': 'Apparence', 'theme': 'Thème',
    'themeSystem': 'Système', 'themeLight': 'Clair', 'themeDark': 'Sombre',
    'language': 'Langue', 'appLanguage': "Langue de l'application",
    'languageAuto': 'Système (auto)', 'account': 'Compte',
    'about': 'À propos', 'aboutTitle': 'À propos de ScreenGuard',
    'appDescription': 'Logiciel de contrôle parental pour gérer le temps d\'écran et l\'utilisation des appareils.',
    'author': 'Auteur', 'version': 'Version',
    'sourceCode': 'Code source', 'licenses': 'Licences',
    'adminTimezone': 'Fuseau horaire administrateur',
    'selectTimezone': 'Choisir un fuseau horaire',
    'search': 'Rechercher...',
    'notSet': 'Non défini',
    'enterPairingCode': 'Saisissez le code de jumelage',
    'enterPairingCodeHint': 'Saisissez le code affiché sur l\'ordinateur.',
    'wrongPairingCode': 'Code incorrect. Encore {n} essais.',
    'pairingCodeExpired': 'Trop de codes incorrects. L\'ordinateur en affichera un nouveau.',
    'deviceNotWaiting': 'Cet ordinateur n\'attend pas d\'approbation pour le moment. Vérifiez qu\'il est allumé et que l\'installateur affiche un code.',
    'lock': 'Verrouiller',
    'lockToday': 'Verrouiller pour aujourd\'hui',
    'lockTodayDesc': 'Se déverrouille tout seul à minuit.',
    'lockUntilUnlocked': 'Verrouiller jusqu\'à déverrouillage',
    'lockUntilUnlockedDesc': 'Reste verrouillé, y compris les jours suivants.',
    'lockKeepsTime': 'Le temps restant est conservé et revient au déverrouillage.',
    'lockedUntilMidnight': 'Verrouillé jusqu\'à minuit',
    'lockedUntilUnlocked': 'Verrouillé jusqu\'à déverrouillage',
    'restoreTime': 'Rétablir le temps',
    'adjustTimeTitle': 'Ajuster le temps d\'aujourd\'hui',
    'addTime': 'Ajouter',
    'removeTime': 'Retirer',
    'hoursShort': 'Heures',
    'minutesShort': 'Min',
    'moreSettings': 'Plus de réglages',
    'moreSettingsDesc': 'Verrouillage, langue des notifications, comptes liés',
    'updateAvailableLong': 'Une version plus récente est disponible.',
    'updateNeedsOnline': 'Mise à jour disponible. Allumez l\'ordinateur pour l\'installer.',
    'updateNow': 'Mettre à jour',
    'allow': 'Autoriser',
    'allowed': 'Autorisés',
    'keepBlocked': 'Laisser bloquée',
    'siteRemove': 'Retirer de la liste',
    'siteRemoved': '{site} retiré',
    'siteInvalid': 'Cela ne ressemble pas à une adresse web (ex. tiktok.com).',
    'sitesBlockedHint': 'Bloqués sur les ordinateurs de l\'enfant',
    'sitesAllowedHint': 'Dans la liste, non bloqués',
    'sitesEmptyBlocked': 'Rien de bloqué pour l’instant',
    'boardMoved': '{app} → {group}',
    'undo': 'Annuler',
    'boardError': 'Échec de l\'enregistrement — réessayez.',
    'newGroupName': 'Nouveau groupe',
    'groupGames': 'Jeux',
    'groupBrowsers': 'Navigateurs web',
    'updateAvailableTitle': 'Nouvelle version disponible',
    'updateAvailableBody': 'ScreenGuard {version} est disponible (vous avez {current}). Téléchargez-la, puis ouvrez le fichier téléchargé et appuyez sur Mettre à jour.',
    'updateAvailableShort': 'La version {version} est disponible',
    'updateDownload': 'Télécharger',
    'updateDownloadHint': 'Ouvrez le fichier téléchargé et appuyez sur Mettre à jour.',
    'updateLater': 'Plus tard',
    'checkUpdates': 'Rechercher les mises à jour',
    'checkUpdatesHint': 'Une fois par jour, demande à GitHub si une nouvelle version de cette appli est sortie.',
    'groupTools': 'Outils',
    'groupSystem': 'Système',
    'blockNewApps': 'Bloquer les nouvelles applis',
    'blockNewConfirmEmpty': 'Aucune appli n\'a encore été utilisée sur ce profil : toute appli ouverte sera bloquée jusqu\'à ce que vous l\'autorisiez. Activer quand même ?',
    'blockedNewHere': 'Les nouvelles applis arrivent ici.',
    'newBadge': 'nouv.',
    'newAppsBlocked': 'Nouvelles applis bloquées ({n})',
    'childTriedApp': '{child} a essayé d’ouvrir {app}',
    'blockNewOn': 'Les nouvelles applis seront bloquées. Les applis déjà utilisées ne changent pas.',
    'blockNewOff': 'Les nouvelles applis ne sont plus bloquées.',
    'usedOfToday': '{used} sur {limit} aujourd\'hui',
    'usedToday': '{used} aujourd\'hui',
    'blockedToday': 'Bloqué aujourd\'hui',
    'extraToday': 'Temps en plus aujourd\'hui',
    'webPages': 'Pages web',
    'apps': 'Applis',
    'appsOf': 'Applis · {name}',
    'appsCount': 'Applis : {n}',
    'appsBlockedCount': 'Bloquées : {n}',
    'appsLimitedCount': 'Avec limite : {n}',
    'newCount': 'Nouv. : {n}',
    'newAppsAreBlocked': 'nouvelles applis bloquées',
    'appsHint': 'Touchez une appli pour la bloquer, l’autoriser ou lui donner une limite de temps. Appui long pour la glisser dans une autre case.',
    'appsAllowedHint': 'Sans limite propre',
    'appsEmptyBlocked': 'Rien de bloqué pour l’instant',
    'appsEmptyGroup': 'Aucune appli dans ce groupe',
    'appsEmptyAllowed': 'Toutes les applis sont dans une case ci-dessus',
    'appsNoneYet': 'Aucune appli vue pour l’instant. Elles apparaissent quand l’enfant les utilise.',
    'appsUnsupported': 'Ce serveur ne gère pas encore les applis. Mettez à jour le serveur ScreenGuard.',
    'allowNoLimit': 'Autoriser sans limite',
    'moveToGroup': 'Limiter avec {group}',
    'newGroup': 'Nouveau groupe',
    'newGroupEllipsis': 'Nouveau groupe avec sa propre limite…',
    'nowIn': 'Actuellement : {group}',
    'blockNewHintOn': 'Les applis que l’enfant ouvre pour la première fois restent bloquées jusqu’à ce que vous les autorisiez. Les applis des groupes Outils et Système s’ouvrent sans demander.',
    'blockNewHintOff': 'Les nouvelles applis sont utilisables tout de suite.',
    'deleteGroupTitle': 'Supprimer « {group} » ?',
    'deleteGroupBody': 'Ses applis sont de nouveau autorisées sans cette limite.',
    'groupLimitsDesc': 'Temps pour toutes les applis de ce groupe ensemble, par jour. Compte aussi dans la limite de temps d’écran.',
    'sitesHint': 'Touchez un site pour le bloquer ou l’autoriser. Bloquer un site bloque aussi ses sous-domaines.',
    'sitesEmptyAllowed': 'Les sites de nouveau autorisés restent listés ici',
    'webPagesOf': 'Pages web · {name}',
    'sitesBlockedCount': 'Bloqués : {n}',
    'sitesAllowedCount': 'Autorisés : {n}',
    'daysLabel': 'Jours',
    'everyDay': 'Tous les jours',
  };

  static const _de = <String, String>{
    'profiles': 'Profile', 'devices': 'Geräte', 'settings': 'Einstellungen',
    'cancel': 'Abbrechen', 'save': 'Speichern', 'confirm': 'Bestätigen',
    'errOffline': 'Server nicht erreichbar. Prüfe die Netzwerkverbindung des Telefons.',
    'errTimeout': 'Der Server hat nicht rechtzeitig geantwortet. Bitte erneut versuchen.',
    'errServer': 'Auf dem Server ist ein Problem aufgetreten. Später erneut versuchen.',
    'errUnexpected': 'Etwas ist schiefgelaufen.',
    'details': 'Details',
    'hideDetails': 'Details ausblenden',
    'insecureHttp': 'Diese Verbindung ist nicht verschlüsselt (http). Nutze sie nur im Heimnetz.',
    'refresh': 'Aktualisieren',
    'previousWeek': 'Vorherige Woche',
    'nextWeek': 'Nächste Woche',
    'editWindow': 'Zeitfenster bearbeiten',
    'deleteWindow': 'Zeitfenster löschen',
    'windowEndBeforeStart': 'Das Ende muss nach dem Beginn liegen. Für „bis Mitternacht“ 23:59 wählen.',
    'timeRequestsTitle': 'Bitten um mehr Zeit',
    'asksMoreComputer': '{child} bittet um {n} Minuten mehr am Computer',
    'asksMoreGroup': '{child} bittet um {n} Minuten mehr für {group}',
    'addRequestedTime': 'Zeit geben',
    'givePass': 'Freigabe geben',
    'sayNo': 'Nein',
    'requestAdded': '{n} Minuten hinzugefügt.',
    'allowedUntil': 'Heute erlaubt bis {time}.',
    'passGiven': 'Freigabe erteilt: {n} Min. ohne Limits.',
    'requestDeclined': 'Bitte abgelehnt.',
    'requestGone': 'Diese Bitte wurde schon beantwortet oder ist abgelaufen.',
    'requestGroupNoTime': 'Diese Gruppe hat heute kein Zeitlimit, es gibt also nichts hinzuzufügen. Gib eine Freigabe oder lehne ab.',
    'notifications': 'Benachrichtigungen',
    'notificationsHint': 'Experimentell. Fragt etwa alle 15 Minuten beim Server nach Bitten der Kinder und neuen Geräten. Wenn das Telefon nicht benutzt wird, fragt Android eventuell seltener.',
    'whatsNewTitle': 'Neu in dieser Version',
    'whatsNewText': 'Benachrichtigungen (experimentell): Die App meldet, wenn dein Kind um mehr Zeit oder eine App bittet und wenn ein neuer Computer auf Freigabe wartet.\n\nSie fragt etwa alle 15 Minuten beim Server nach, manchmal deutlich später, und nur wenn sie ihn erreicht. In den Einstellungen abschaltbar.\n\nBitten um mehr Zeit kannst du jetzt auch hier beantworten (eigener Server ab 0.10.36).',
    'notifTimeTitle': 'Bitte um mehr Zeit',
    'notifAppTitle': 'Eine App wartet auf deine Antwort',
    'notifDeviceTitle': 'Neues Gerät wartet auf Genehmigung',
    'notifDeviceBody': '{name} möchte hinzugefügt werden. Öffne die App und gib den Kopplungscode ein.',
    'notifChannelRequests': 'Bitten der Kinder',
    'notifChannelUpdates': 'App-Updates',
    'retry': 'Wiederholen', 'signOut': 'Abmelden', 'changeServer': 'Server wechseln',
    'create': 'Erstellen', 'send': 'Senden', 'connect': 'Verbinden',
    'rename': 'Umbenennen', 'delete': 'Löschen', 'failedToLoad': 'Laden fehlgeschlagen',
    'now': 'Jetzt',
    'connectToServer': 'Mit Server verbinden',
    'findServerDesc': 'Finden Sie Ihren ScreenGuard-Server im lokalen Netzwerk.',
    'nearbyServers': 'Server in der Nähe', 'scan': 'Scannen',
    'noServersFound': 'Keine Server in diesem Netzwerk gefunden.',
    'manualEntry': 'Manuelle Eingabe', 'serverAddress': 'Serveradresse',
    'serverAddressHint': '192.168.1.10 oder https://host',
    'connectManually': 'Manuell verbinden',
    'cannotReachAt': 'Server unter {url} nicht erreichbar',
    'cannotReachAddr': 'Server nicht erreichbar. Adresse und Port prüfen.',
    'useCloud': 'ScreenGuard Cloud verwenden',
    'cannotReachCloud': 'ScreenGuard Cloud nicht erreichbar. Internetverbindung prüfen.',
    'useCloudDesc': 'Bei Ihrem Cloud-Konto anmelden – keine Serveradresse nötig.',
    'orSelfHosted': 'Oder mit einem selbst gehosteten Server verbinden',
    'signIn': 'Anmelden', 'createAdmin': 'Administrator-Konto erstellen',
    'createAdminDesc': 'Erstellen Sie Administrator-Anmeldedaten für Ihren Server.',
    'signInDesc': 'Melden Sie sich an, um die Kindersicherung zu verwalten.',
    'username': 'Benutzername', 'password': 'Passwort',
    'createAccount': 'Konto erstellen',
    'connectionError': 'Verbindungsfehler. Bitte erneut versuchen.',
    'noAnswerMaybeSaved': 'Keine Antwort vom Server. Aktualisieren Sie, um zu prüfen, ob die Änderung gespeichert wurde, bevor Sie es erneut versuchen.',
    'newProfile': 'Neues Profil', 'profileNameLabel': 'Name',
    'noProfilesYet': 'Keine Profile. Tippen Sie auf +, um eines zu erstellen.',
    'locked': 'Gesperrt', 'profileTitle': 'Profil',
    'devicesWaiting': '{n} Gerät(e) warten auf Genehmigung',
    'devicesOnline': '{a}/{b} Geräte online',
    'usedNoLimit': '{u} genutzt · kein Limit',
    'usedWithLimit': '{u} genutzt · {r} verbleibend von {l}',
    'today': 'Heute', 'noLimit': 'Kein Limit',
    'adjust': 'Anpassen', 'reset': 'Zurücksetzen', 'apply': 'Anwenden',
    'lockNow': 'Jetzt sperren',
    'lockNowConfirmTitle': 'Jetzt sperren?',
    'lockNowConfirmBody': 'Damit wird die verbleibende Bildschirmzeit von heute auf null gesetzt.',
    'unlock': 'Entsperren',
    'unlockConfirmTitle': 'Bildschirmzeit entsperren?',
    'unlockConfirmBody': 'Normales Tageszeitlimit wiederherstellen?',
    'message': 'Nachricht', 'sendMessage': 'Nachricht senden',
    'messageToUser': 'Nachricht an Benutzer…',
    'messageSent': 'Nachricht gesendet', 'timeAdjusted': 'Zeit angepasst',
    'screenTimeLocked': 'Bildschirmzeit gesperrt',
    'screenTimeUnlocked': 'Bildschirmzeit entsperrt',
    'usedOf': '{u} genutzt', 'usedOfLimit': '{u} genutzt von {l}',
    'timeAdjustmentLabel': 'Anpassung {a}',
    'limitsSaved': 'Limits gespeichert', 'scheduleSaved': 'Zeitplan gespeichert',
    'languageSaved': 'Sprache gespeichert',
    'notifLanguage': 'Benachrichtigungssprache',
    'keepTasksRunning': 'Apps und Aufgaben während der Sperre weiterlaufen lassen',
    'keepTasksRunningHint': 'Hält den Anmeldebildschirm gesperrt, ohne die Sitzung zu beenden.',
    'lockBehaviorSaved': 'Sperrverhalten gespeichert',
    'linkedAccounts': 'Verknüpfte Konten',
    'renameProfile': 'Profil umbenennen',
    'deleteProfileTitle': 'Profil löschen?',
    'deleteProfileBody': 'Das Profil und alle zugehörigen Einstellungen werden dauerhaft gelöscht.',
    'dailyLimits': 'Tägliche Limits',
    'dailyLimitsDesc': 'Maximale Bildschirmzeit pro Tag. Leer lassen für kein Limit.',
    'saveLimits': 'Limits speichern',
    'noLimitShort': 'Kein Limit', 'blocked': 'Gesperrt',
    'block': 'Sperren', 'clear': 'Löschen', 'addLimit': 'Limit hinzufügen',
    'timeWindows': 'Erlaubte Zeitfenster',
    'timeWindowsDesc': 'Bildschirmzeit ist nur in diesen Fenstern erlaubt.',
    'noWindows': 'Keine Fenster gesetzt — alle Stunden erlaubt.',
    'addWindow': 'Fenster hinzufügen', 'saveWindows': 'Fenster speichern',
    'addTimeWindow': 'Zeitfenster hinzufügen', 'editTimeWindow': 'Zeitfenster bearbeiten',
    'dayLabel': 'Tag', 'start': 'Beginn', 'end': 'Ende',
    'chartUsage': 'Nutzung',
    'noDevicesYet': 'Noch keine Geräte registriert',
    'noDevicesDesc': 'Installieren Sie den Agent auf einem verwalteten Computer, um zu beginnen.',
    'userCount': '{n} Benutzer',
    'statusPending': 'Ausstehend', 'statusRemoving': 'Wird entfernt',
    'statusDisabled': 'Deaktiviert', 'statusOnline': 'Online', 'statusOffline': 'Offline',
    'deviceTitle': 'Gerät',
    'waitingApproval': 'Wartet auf Genehmigung',
    'pairingCode': 'Kopplungscode', 'acceptDevice': 'Gerät akzeptieren',
    'managedUsers': 'Verwaltete Benutzer', 'noUsersYet': 'Noch keine Benutzer erkannt.',
    'renameDevice': 'Gerät umbenennen',
    'deleteDeviceTitle': 'Gerät löschen?',
    'deleteDeviceBody': 'Das Gerät wird beim nächsten Verbinden getrennt.',
    'forceRemoveTitle': 'Zwangsweise entfernen?',
    'forceRemoveBody': 'Der Gerätedatensatz wird sofort dauerhaft vom Server gelöscht.',
    'forceRemoveMenu': 'Zwangsweise entfernen',
    'userLinked': 'Benutzer verknüpft', 'userUnlinked': 'Benutzer getrennt',
    'deviceAccepted': 'Gerät akzeptiert', 'deletionCancelled': 'Löschung abgebrochen',
    'unmanaged': 'Nicht verwaltet', 'undoDeletion': 'Löschen rückgängig',
    'copiedToClipboard': 'In Zwischenablage kopiert',
    'lastSeen': 'Zuletzt gesehen', 'timezone': 'Zeitzone',
    'agentVersion': 'Version', 'machineId': 'Geräte-ID', 'copyId': 'ID kopieren',
    'statusPendingApproval': 'Genehmigung ausstehend', 'statusPendingRemoval': 'Entfernung ausstehend',
    'recentLogs': 'Aktuelle Protokolle', 'loadLogs': 'Protokolle laden', 'refreshLogs': 'Aktualisieren',
    'agentOfflineLogs': 'Agent ist offline — verbinden Sie ihn, um Protokolle zu laden',
    'logsEmpty': 'Keine Protokollzeilen zurückgegeben',
    'showAgentLogs': 'Agentprotokolle anzeigen',
    'showAgentLogsHint': 'Protokollbereich auf der Detailseite jedes Agenten ein- oder ausblenden',
    'updateAvailable': 'Update verfügbar',
    'updateAgent': 'Agenten aktualisieren',
    'updateAgentTitle': 'Agenten aktualisieren?',
    'updateAgentBody': 'Der Agent lädt die neueste Version herunter, installiert sie und startet dann neu. Er ist kurz offline.',
    'updateTriggered': 'Update ausgelöst — Agent wird in Kürze neu gestartet.',
    'never': 'nie', 'justNow': 'gerade eben',
    'minutesAgo': 'vor {n} Min.', 'hoursAgo': 'vor {n} Std.', 'daysAgo': 'vor {n} Tagen',
    'day0': 'Mo', 'day1': 'Di', 'day2': 'Mi', 'day3': 'Do',
    'day4': 'Fr', 'day5': 'Sa', 'day6': 'So',
    'dayFull0': 'Montag', 'dayFull1': 'Dienstag', 'dayFull2': 'Mittwoch',
    'dayFull3': 'Donnerstag', 'dayFull4': 'Freitag', 'dayFull5': 'Samstag', 'dayFull6': 'Sonntag',
    'dayLetter0': 'M', 'dayLetter1': 'D', 'dayLetter2': 'M', 'dayLetter3': 'D',
    'dayLetter4': 'F', 'dayLetter5': 'S', 'dayLetter6': 'S',
    'settingsTitle': 'Einstellungen', 'appearance': 'Erscheinungsbild', 'theme': 'Thema',
    'themeSystem': 'System', 'themeLight': 'Hell', 'themeDark': 'Dunkel',
    'language': 'Sprache', 'appLanguage': 'App-Sprache',
    'languageAuto': 'System (auto)', 'account': 'Konto',
    'about': 'Über', 'aboutTitle': 'Über ScreenGuard',
    'appDescription': 'Kindersicherungssoftware zur Verwaltung von Bildschirmzeit und Gerätenutzung.',
    'author': 'Autor', 'version': 'Version',
    'sourceCode': 'Quellcode', 'licenses': 'Lizenzen',
    'adminTimezone': 'Administrator-Zeitzone',
    'selectTimezone': 'Zeitzone auswählen',
    'search': 'Suchen...',
    'notSet': 'Nicht gesetzt',
    'enterPairingCode': 'Kopplungscode eingeben',
    'enterPairingCodeHint': 'Gib den Code ein, der auf dem Computer angezeigt wird.',
    'wrongPairingCode': 'Falscher Code. Noch {n} Versuche.',
    'pairingCodeExpired': 'Zu viele falsche Codes. Der Computer zeigt einen neuen an.',
    'deviceNotWaiting': 'Dieser Computer wartet gerade nicht auf Freigabe. Prüfe, ob er eingeschaltet ist und das Installationsprogramm einen Code anzeigt.',
    'lock': 'Sperren',
    'lockToday': 'Für heute sperren',
    'lockTodayDesc': 'Wird um Mitternacht automatisch entsperrt.',
    'lockUntilUnlocked': 'Sperren, bis ich entsperre',
    'lockUntilUnlockedDesc': 'Bleibt gesperrt, auch an den folgenden Tagen.',
    'lockKeepsTime': 'Die restliche Zeit bleibt erhalten und ist nach dem Entsperren wieder da.',
    'lockedUntilMidnight': 'Gesperrt bis Mitternacht',
    'lockedUntilUnlocked': 'Gesperrt, bis du entsperrst',
    'restoreTime': 'Zeit wiederherstellen',
    'adjustTimeTitle': 'Heutige Zeit anpassen',
    'addTime': 'Hinzufügen',
    'removeTime': 'Abziehen',
    'hoursShort': 'Std.',
    'minutesShort': 'Min',
    'moreSettings': 'Weitere Einstellungen',
    'moreSettingsDesc': 'Sperrverhalten, Benachrichtigungssprache, verknüpfte Konten',
    'updateAvailableLong': 'Eine neuere Version ist verfügbar.',
    'updateNeedsOnline': 'Update verfügbar. Schalte den Computer ein, um es zu installieren.',
    'updateNow': 'Aktualisieren',
    'allow': 'Erlauben',
    'allowed': 'Erlaubt',
    'keepBlocked': 'Gesperrt lassen',
    'siteRemove': 'Von der Liste entfernen',
    'siteRemoved': '{site} entfernt',
    'siteInvalid': 'Das sieht nicht nach einer Webadresse aus (z. B. tiktok.com).',
    'sitesBlockedHint': 'Auf den Computern des Kindes gesperrt',
    'sitesAllowedHint': 'Auf der Liste, nicht gesperrt',
    'sitesEmptyBlocked': 'Noch nichts gesperrt',
    'boardMoved': '{app} → {group}',
    'undo': 'Rückgängig',
    'boardError': 'Speichern fehlgeschlagen — bitte erneut versuchen.',
    'newGroupName': 'Neue Gruppe',
    'groupGames': 'Spiele',
    'groupBrowsers': 'Webbrowser',
    'updateAvailableTitle': 'Neue Version verfügbar',
    'updateAvailableBody': 'ScreenGuard {version} ist verfügbar (du hast {current}). Lade sie herunter, öffne dann die Datei und tippe auf Aktualisieren.',
    'updateAvailableShort': 'Version {version} ist verfügbar',
    'updateDownload': 'Herunterladen',
    'updateDownloadHint': 'Öffne die heruntergeladene Datei und tippe auf Aktualisieren.',
    'updateLater': 'Später',
    'checkUpdates': 'Nach Updates suchen',
    'checkUpdatesHint': 'Fragt einmal am Tag bei GitHub, ob es eine neue Version dieser App gibt.',
    'groupTools': 'Werkzeuge',
    'groupSystem': 'System',
    'blockNewApps': 'Neue Apps sperren',
    'blockNewConfirmEmpty': 'In diesem Profil wurde noch keine App genutzt, also wird jede geöffnete App gesperrt, bis du sie erlaubst. Trotzdem einschalten?',
    'blockedNewHere': 'Neue Apps landen hier.',
    'newBadge': 'neu',
    'newAppsBlocked': 'Neue Apps gesperrt ({n})',
    'childTriedApp': '{child} wollte {app} öffnen',
    'blockNewOn': 'Neue Apps werden gesperrt. Bereits genutzte Apps bleiben, wie sie sind.',
    'blockNewOff': 'Neue Apps werden nicht mehr gesperrt.',
    'usedOfToday': '{used} von {limit} heute',
    'usedToday': '{used} heute',
    'blockedToday': 'Heute gesperrt',
    'extraToday': 'Extrazeit heute',
    'webPages': 'Webseiten',
    'apps': 'Apps',
    'appsOf': 'Apps · {name}',
    'appsCount': 'Apps: {n}',
    'appsBlockedCount': 'Gesperrt: {n}',
    'appsLimitedCount': 'Mit Limit: {n}',
    'newCount': 'Neu: {n}',
    'newAppsAreBlocked': 'neue Apps gesperrt',
    'appsHint': 'Tippe auf eine App, um sie zu sperren, zu erlauben oder ihr ein Zeitlimit zu geben. Lange drücken, um sie in ein anderes Feld zu ziehen.',
    'appsAllowedHint': 'Ohne eigenes Limit',
    'appsEmptyBlocked': 'Noch nichts gesperrt',
    'appsEmptyGroup': 'Keine Apps in dieser Gruppe',
    'appsEmptyAllowed': 'Jede App ist in einem Feld oben',
    'appsNoneYet': 'Noch keine Apps gesehen. Sie erscheinen, sobald das Kind sie nutzt.',
    'appsUnsupported': 'Dieser Server verwaltet noch keine Apps. Aktualisiere den ScreenGuard-Server.',
    'allowNoLimit': 'Ohne Limit erlauben',
    'moveToGroup': 'Mit {group} begrenzen',
    'newGroup': 'Neue Gruppe',
    'newGroupEllipsis': 'Neue Gruppe mit eigenem Limit…',
    'nowIn': 'Jetzt: {group}',
    'blockNewHintOn': 'Apps, die das Kind zum ersten Mal öffnet, bleiben gesperrt, bis du sie erlaubst. Apps in Werkzeuge und System starten ohne Nachfrage.',
    'blockNewHintOff': 'Neue Apps können sofort genutzt werden.',
    'deleteGroupTitle': '„{group}“ löschen?',
    'deleteGroupBody': 'Ihre Apps sind dann wieder ohne dieses Limit erlaubt.',
    'groupLimitsDesc': 'Zeit für alle Apps dieser Gruppe zusammen, pro Tag. Zählt auch zum Bildschirmzeit-Limit.',
    'sitesHint': 'Tippe auf eine Seite, um sie zu sperren oder zu erlauben. Das Sperren gilt auch für Subdomains.',
    'sitesEmptyAllowed': 'Wieder erlaubte Seiten bleiben hier gelistet',
    'webPagesOf': 'Webseiten · {name}',
    'sitesBlockedCount': 'Gesperrt: {n}',
    'sitesAllowedCount': 'Erlaubt: {n}',
    'daysLabel': 'Tage',
    'everyDay': 'Jeden Tag',
  };

  static const _pt = <String, String>{
    'profiles': 'Perfis', 'devices': 'Dispositivos', 'settings': 'Configurações',
    'cancel': 'Cancelar', 'save': 'Salvar', 'confirm': 'Confirmar',
    'errOffline': 'Não foi possível contactar o servidor. Verifique a conexão de rede do telefone.',
    'errTimeout': 'O servidor não respondeu a tempo. Tente novamente.',
    'errServer': 'O servidor teve um problema. Tente mais tarde.',
    'errUnexpected': 'Algo deu errado.',
    'details': 'Detalhes',
    'hideDetails': 'Ocultar detalhes',
    'insecureHttp': 'Esta conexão não é criptografada (http). Use-a apenas na sua rede doméstica.',
    'refresh': 'Atualizar',
    'previousWeek': 'Semana anterior',
    'nextWeek': 'Próxima semana',
    'editWindow': 'Editar janela de horário',
    'deleteWindow': 'Excluir janela de horário',
    'windowEndBeforeStart': 'O fim deve ser depois do início. Para “até a meia-noite”, use 23:59.',
    'timeRequestsTitle': 'Pedidos de mais tempo',
    'asksMoreComputer': '{child} pede mais {n} minutos no computador',
    'asksMoreGroup': '{child} pede mais {n} minutos de {group}',
    'addRequestedTime': 'Dar tempo',
    'givePass': 'Dar um passe',
    'sayNo': 'Não',
    'requestAdded': 'Foram adicionados {n} minutos.',
    'allowedUntil': 'Permitido hoje até às {time}.',
    'passGiven': 'Passe dado: {n} min sem limites.',
    'requestDeclined': 'Pedido recusado.',
    'requestGone': 'Este pedido já foi respondido ou expirou.',
    'requestGroupNoTime': 'Esse grupo não tem limite de tempo hoje, por isso não há nada a adicionar. Dê um passe ou recuse.',
    'notifications': 'Notificações',
    'notificationsHint': 'Experimental. Mais ou menos a cada 15 minutos pergunta ao servidor por pedidos das crianças e dispositivos novos. O Android pode perguntar menos vezes quando o telefone não está a ser usado.',
    'whatsNewTitle': 'Novidades',
    'whatsNewText': 'Notificações (experimentais): a aplicação avisa quando a criança pede mais tempo ou uma aplicação, e quando um computador novo aguarda aprovação.\n\nPergunta ao servidor mais ou menos a cada 15 minutos, por vezes muito mais tarde, e só quando o consegue contactar. Pode ser desligado nas Definições.\n\nAgora também pode responder aqui aos pedidos de mais tempo (servidor próprio 0.10.36 ou posterior).',
    'notifTimeTitle': 'Pedido de mais tempo',
    'notifAppTitle': 'Uma app aguarda a sua resposta',
    'notifDeviceTitle': 'Novo dispositivo aguardando aprovação',
    'notifDeviceBody': '{name} quer ser adicionado. Abra a app e digite o código de emparelhamento.',
    'notifChannelRequests': 'Pedidos das crianças',
    'notifChannelUpdates': 'Atualizações da app',
    'retry': 'Tentar novamente', 'signOut': 'Sair', 'changeServer': 'Mudar servidor',
    'create': 'Criar', 'send': 'Enviar', 'connect': 'Conectar',
    'rename': 'Renomear', 'delete': 'Excluir', 'failedToLoad': 'Falha ao carregar',
    'now': 'Agora',
    'connectToServer': 'Conectar ao servidor',
    'findServerDesc': 'Encontre seu servidor ScreenGuard na rede local.',
    'nearbyServers': 'Servidores próximos', 'scan': 'Escanear',
    'noServersFound': 'Nenhum servidor encontrado nesta rede.',
    'manualEntry': 'Entrada manual', 'serverAddress': 'Endereço do servidor',
    'serverAddressHint': '192.168.1.10 ou https://host',
    'connectManually': 'Conectar manualmente',
    'cannotReachAt': 'Não é possível alcançar o servidor em {url}',
    'cannotReachAddr': 'Não é possível alcançar o servidor. Verifique o endereço e a porta.',
    'useCloud': 'Usar o ScreenGuard Cloud',
    'cannotReachCloud': 'Não é possível alcançar o ScreenGuard Cloud. Verifique sua conexão com a internet.',
    'useCloudDesc': 'Entre na sua conta na nuvem — sem endereço de servidor.',
    'orSelfHosted': 'Ou conecte-se a um servidor auto-hospedado',
    'signIn': 'Entrar', 'createAdmin': 'Criar conta de administrador',
    'createAdminDesc': 'Crie credenciais de administrador para o seu servidor.',
    'signInDesc': 'Entre para gerenciar o controle parental.',
    'username': 'Usuário', 'password': 'Senha',
    'createAccount': 'Criar conta',
    'connectionError': 'Erro de conexão. Tente novamente.',
    'noAnswerMaybeSaved': 'O servidor não respondeu. Atualize para verificar se a alteração foi salva antes de tentar novamente.',
    'newProfile': 'Novo perfil', 'profileNameLabel': 'Nome',
    'noProfilesYet': 'Sem perfis. Toque em + para criar um.',
    'locked': 'Bloqueado', 'profileTitle': 'Perfil',
    'devicesWaiting': '{n} dispositivo(s) aguardando aprovação',
    'devicesOnline': '{a}/{b} dispositivos online',
    'usedNoLimit': '{u} usado · sem limite',
    'usedWithLimit': '{u} usado · {r} restante de {l}',
    'today': 'Hoje', 'noLimit': 'Sem limite',
    'adjust': 'Ajustar', 'reset': 'Redefinir', 'apply': 'Aplicar',
    'lockNow': 'Bloquear agora',
    'lockNowConfirmTitle': 'Bloquear agora?',
    'lockNowConfirmBody': 'Isso zerará o tempo de tela restante de hoje.',
    'unlock': 'Desbloquear',
    'unlockConfirmTitle': 'Desbloquear o tempo de tela?',
    'unlockConfirmBody': 'Restaurar o limite de tempo normal de hoje?',
    'message': 'Mensagem', 'sendMessage': 'Enviar mensagem',
    'messageToUser': 'Mensagem para o usuário…',
    'messageSent': 'Mensagem enviada', 'timeAdjusted': 'Tempo ajustado',
    'screenTimeLocked': 'Tempo de tela bloqueado',
    'screenTimeUnlocked': 'Tempo de tela desbloqueado',
    'usedOf': '{u} usado', 'usedOfLimit': '{u} usado de {l}',
    'timeAdjustmentLabel': 'ajuste {a}',
    'limitsSaved': 'Limites salvos', 'scheduleSaved': 'Agenda salva',
    'languageSaved': 'Idioma salvo',
    'notifLanguage': 'Idioma das notificações',
    'keepTasksRunning': 'Manter aplicativos e tarefas em execução durante o bloqueio',
    'keepTasksRunningHint': 'Mantém a tela de login bloqueada sem encerrar a sessão.',
    'lockBehaviorSaved': 'Comportamento do bloqueio salvo',
    'linkedAccounts': 'Contas vinculadas',
    'renameProfile': 'Renomear perfil',
    'deleteProfileTitle': 'Excluir perfil?',
    'deleteProfileBody': 'Isso excluirá permanentemente o perfil e todas as suas configurações.',
    'dailyLimits': 'Limites diários',
    'dailyLimitsDesc': 'Tempo máximo de tela por dia. Deixe em branco para sem limite.',
    'saveLimits': 'Salvar limites',
    'noLimitShort': 'Sem limite', 'blocked': 'Bloqueado',
    'block': 'Bloquear', 'clear': 'Limpar', 'addLimit': 'Adicionar limite',
    'timeWindows': 'Janelas de tempo permitidas',
    'timeWindowsDesc': 'O tempo de tela só é permitido durante essas janelas.',
    'noWindows': 'Sem janelas definidas — todas as horas permitidas.',
    'addWindow': 'Adicionar janela', 'saveWindows': 'Salvar janelas',
    'addTimeWindow': 'Adicionar janela de tempo', 'editTimeWindow': 'Editar janela de tempo',
    'dayLabel': 'Dia', 'start': 'Início', 'end': 'Fim',
    'chartUsage': 'Uso',
    'noDevicesYet': 'Nenhum dispositivo registrado',
    'noDevicesDesc': 'Instale o agente em um computador gerenciado para começar.',
    'userCount': '{n} usuário(s)',
    'statusPending': 'Pendente', 'statusRemoving': 'Removendo',
    'statusDisabled': 'Desativado', 'statusOnline': 'Online', 'statusOffline': 'Offline',
    'deviceTitle': 'Dispositivo',
    'waitingApproval': 'Aguardando aprovação',
    'pairingCode': 'Código de emparelhamento', 'acceptDevice': 'Aceitar dispositivo',
    'managedUsers': 'Usuários gerenciados', 'noUsersYet': 'Nenhum usuário detectado ainda.',
    'renameDevice': 'Renomear dispositivo',
    'deleteDeviceTitle': 'Excluir dispositivo?',
    'deleteDeviceBody': 'O dispositivo será desvinculado na próxima vez que se conectar.',
    'forceRemoveTitle': 'Remover forçadamente?',
    'forceRemoveBody': 'O registro do dispositivo será excluído permanentemente do servidor imediatamente.',
    'forceRemoveMenu': 'Remover forçadamente',
    'userLinked': 'Usuário vinculado', 'userUnlinked': 'Usuário desvinculado',
    'deviceAccepted': 'Dispositivo aceito', 'deletionCancelled': 'Exclusão cancelada',
    'unmanaged': 'Não gerenciado', 'undoDeletion': 'Desfazer exclusão',
    'copiedToClipboard': 'Copiado para a área de transferência',
    'lastSeen': 'Última vez visto', 'timezone': 'Fuso horário',
    'agentVersion': 'Versão', 'machineId': 'ID da máquina', 'copyId': 'Copiar ID',
    'statusPendingApproval': 'Aprovação pendente', 'statusPendingRemoval': 'Remoção pendente',
    'recentLogs': 'Registos recentes', 'loadLogs': 'Carregar registos', 'refreshLogs': 'Atualizar',
    'agentOfflineLogs': 'O agente está offline — conecte-o para carregar registos',
    'logsEmpty': 'Nenhuma linha de registo devolvida',
    'showAgentLogs': 'Mostrar registros do agente',
    'showAgentLogsHint': 'Exibe ou oculta a seção de registros na página de detalhes de cada agente',
    'updateAvailable': 'atualização disponível',
    'updateAgent': 'Atualizar agente',
    'updateAgentTitle': 'Atualizar agente?',
    'updateAgentBody': 'O agente irá baixar e instalar a versão mais recente e reiniciar. Ficará brevemente offline.',
    'updateTriggered': 'Atualização iniciada — o agente reiniciará em breve.',
    'never': 'nunca', 'justNow': 'agora mesmo',
    'minutesAgo': '{n} min atrás', 'hoursAgo': '{n} h atrás', 'daysAgo': '{n} d atrás',
    'day0': 'Seg', 'day1': 'Ter', 'day2': 'Qua', 'day3': 'Qui',
    'day4': 'Sex', 'day5': 'Sáb', 'day6': 'Dom',
    'dayFull0': 'Segunda', 'dayFull1': 'Terça', 'dayFull2': 'Quarta',
    'dayFull3': 'Quinta', 'dayFull4': 'Sexta', 'dayFull5': 'Sábado', 'dayFull6': 'Domingo',
    'dayLetter0': 'S', 'dayLetter1': 'T', 'dayLetter2': 'Q', 'dayLetter3': 'Q',
    'dayLetter4': 'S', 'dayLetter5': 'S', 'dayLetter6': 'D',
    'settingsTitle': 'Configurações', 'appearance': 'Aparência', 'theme': 'Tema',
    'themeSystem': 'Sistema', 'themeLight': 'Claro', 'themeDark': 'Escuro',
    'language': 'Idioma', 'appLanguage': 'Idioma do app',
    'languageAuto': 'Sistema (auto)', 'account': 'Conta',
    'about': 'Sobre', 'aboutTitle': 'Sobre o ScreenGuard',
    'appDescription': 'Software de controle parental para gerenciar o tempo de tela e o uso de dispositivos.',
    'author': 'Autor', 'version': 'Versão',
    'sourceCode': 'Código-fonte', 'licenses': 'Licenças',
    'adminTimezone': 'Fuso horário do administrador',
    'selectTimezone': 'Selecionar fuso horário',
    'search': 'Pesquisar...',
    'notSet': 'Não definido',
    'enterPairingCode': 'Digite o código de emparelhamento',
    'enterPairingCodeHint': 'Digite o código exibido no computador.',
    'wrongPairingCode': 'Código errado. Restam {n} tentativas.',
    'pairingCodeExpired': 'Códigos errados demais. O computador mostrará um novo.',
    'deviceNotWaiting': 'Este computador não está aguardando aprovação agora. Verifique se está ligado e se o instalador mostra um código.',
    'lock': 'Bloquear',
    'lockToday': 'Bloquear por hoje',
    'lockTodayDesc': 'Desbloqueia sozinho à meia-noite.',
    'lockUntilUnlocked': 'Bloquear até eu desbloquear',
    'lockUntilUnlockedDesc': 'Continua bloqueado, também nos dias seguintes.',
    'lockKeepsTime': 'O tempo restante é mantido e volta ao desbloquear.',
    'lockedUntilMidnight': 'Bloqueado até a meia-noite',
    'lockedUntilUnlocked': 'Bloqueado até você desbloquear',
    'restoreTime': 'Restaurar tempo',
    'adjustTimeTitle': 'Ajustar o tempo de hoje',
    'addTime': 'Adicionar',
    'removeTime': 'Remover',
    'hoursShort': 'Horas',
    'minutesShort': 'Min',
    'moreSettings': 'Mais configurações',
    'moreSettingsDesc': 'Comportamento do bloqueio, idioma das notificações, contas vinculadas',
    'updateAvailableLong': 'Há uma versão mais recente disponível.',
    'updateNeedsOnline': 'Atualização disponível. Ligue o computador para instalá-la.',
    'updateNow': 'Atualizar',
    'allow': 'Permitir',
    'allowed': 'Permitidos',
    'keepBlocked': 'Manter bloqueado',
    'siteRemove': 'Remover da lista',
    'siteRemoved': '{site} removido',
    'siteInvalid': 'Isso não parece um endereço da web (ex.: tiktok.com).',
    'sitesBlockedHint': 'Bloqueados nos computadores da criança',
    'sitesAllowedHint': 'Na lista, sem bloqueio',
    'sitesEmptyBlocked': 'Nada bloqueado ainda',
    'boardMoved': '{app} → {group}',
    'undo': 'Anular',
    'boardError': 'Não foi possível guardar — tente novamente.',
    'newGroupName': 'Novo grupo',
    'groupGames': 'Jogos',
    'groupBrowsers': 'Navegadores web',
    'updateAvailableTitle': 'Nova versão disponível',
    'updateAvailableBody': 'O ScreenGuard {version} está disponível (você tem {current}). Baixe, abra o arquivo baixado e toque em Atualizar.',
    'updateAvailableShort': 'A versão {version} está disponível',
    'updateDownload': 'Baixar',
    'updateDownloadHint': 'Abra o arquivo baixado e toque em Atualizar.',
    'updateLater': 'Depois',
    'checkUpdates': 'Procurar atualizações',
    'checkUpdatesHint': 'Uma vez por dia, pergunta ao GitHub se há uma nova versão deste app.',
    'groupTools': 'Ferramentas',
    'groupSystem': 'Sistema',
    'blockNewApps': 'Bloquear apps novos',
    'blockNewConfirmEmpty': 'Nenhum app foi usado neste perfil ainda, então todo app aberto ficará bloqueado até você permitir. Ativar mesmo assim?',
    'blockedNewHere': 'Apps novos chegam aqui.',
    'newBadge': 'novo',
    'newAppsBlocked': 'Apps novos bloqueados ({n})',
    'childTriedApp': '{child} tentou abrir {app}',
    'blockNewOn': 'Apps novos serão bloqueados. Os já usados continuam como estão.',
    'blockNewOff': 'Apps novos não são mais bloqueados.',
    'usedOfToday': '{used} de {limit} hoje',
    'usedToday': '{used} hoje',
    'blockedToday': 'Bloqueado hoje',
    'extraToday': 'Tempo extra hoje',
    'webPages': 'Páginas da web',
    'apps': 'Apps',
    'appsOf': 'Apps · {name}',
    'appsCount': 'Apps: {n}',
    'appsBlockedCount': 'Bloqueados: {n}',
    'appsLimitedCount': 'Com limite: {n}',
    'newCount': 'Novos: {n}',
    'newAppsAreBlocked': 'apps novos bloqueados',
    'appsHint': 'Toque num app para bloqueá-lo, permiti-lo ou dar-lhe um limite de tempo. Toque e segure para arrastá-lo para outra caixa.',
    'appsAllowedHint': 'Sem limite próprio',
    'appsEmptyBlocked': 'Nada bloqueado ainda',
    'appsEmptyGroup': 'Nenhum app neste grupo',
    'appsEmptyAllowed': 'Todos os apps estão numa caixa acima',
    'appsNoneYet': 'Nenhum app visto ainda. Aparecem quando a criança os usar.',
    'appsUnsupported': 'Este servidor ainda não gerencia apps. Atualize o servidor ScreenGuard.',
    'allowNoLimit': 'Permitir sem limite',
    'moveToGroup': 'Limitar com {group}',
    'newGroup': 'Novo grupo',
    'newGroupEllipsis': 'Novo grupo com limite próprio…',
    'nowIn': 'Agora: {group}',
    'blockNewHintOn': 'Apps que a criança abre pela primeira vez ficam bloqueados até você permitir. Apps em Ferramentas e Sistema abrem sem pedir.',
    'blockNewHintOff': 'Apps novos podem ser usados na hora.',
    'deleteGroupTitle': 'Excluir “{group}”?',
    'deleteGroupBody': 'Os apps dele voltam a ser permitidos sem este limite.',
    'groupLimitsDesc': 'Tempo para todos os apps deste grupo juntos, por dia. Também conta para o limite de tempo de tela.',
    'sitesHint': 'Toque num site para bloqueá-lo ou permiti-lo. Bloquear um site bloqueia também os subdomínios.',
    'sitesEmptyAllowed': 'Sites que você voltar a permitir ficam listados aqui',
    'webPagesOf': 'Páginas da web · {name}',
    'sitesBlockedCount': 'Bloqueados: {n}',
    'sitesAllowedCount': 'Permitidos: {n}',
    'daysLabel': 'Dias',
    'everyDay': 'Todos os dias',
  };

  static const _strings = <String, Map<String, String>>{
    'en': _en, 'pl': _pl, 'es': _es, 'fr': _fr, 'de': _de, 'pt': _pt,
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      Future.value(AppLocalizations.current = AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
