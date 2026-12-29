class ProfileSummary {
  final String id;
  final String displayName;
  final int? remainingMinutes;
  final int? limitMinutes;
  final int usedMinutes;
  final String enforce;
  final int agentsOnline;
  final int agentsTotal;

  const ProfileSummary({
    required this.id,
    required this.displayName,
    this.remainingMinutes,
    this.limitMinutes,
    required this.usedMinutes,
    required this.enforce,
    required this.agentsOnline,
    required this.agentsTotal,
  });

  factory ProfileSummary.fromJson(Map<String, dynamic> j) => ProfileSummary(
        id: j['id'] as String,
        displayName: j['display_name'] as String,
        remainingMinutes: j['remaining_minutes'] as int?,
        limitMinutes: j['limit_minutes'] as int?,
        usedMinutes: (j['used_minutes'] as int?) ?? 0,
        enforce: (j['enforce'] as String?) ?? 'allow',
        agentsOnline: (j['agents_online'] as int?) ?? 0,
        agentsTotal: (j['agents_total'] as int?) ?? 0,
      );
}

class Profile {
  final String id;
  final String displayName;
  final String language;
  final bool preserveTasksOnLock;
  final int lockoutGraceMinutes;
  final List<Schedule> schedules;
  final List<DailyLimit> dailyLimits;
  final List<AgentUser> agentUsers;

  const Profile({
    required this.id,
    required this.displayName,
    required this.language,
    required this.preserveTasksOnLock,
    required this.lockoutGraceMinutes,
    required this.schedules,
    required this.dailyLimits,
    required this.agentUsers,
  });

  factory Profile.fromJson(Map<String, dynamic> j) {
    final p = j['profile'] as Map<String, dynamic>;
    return Profile(
      id: p['id'] as String,
      displayName: p['display_name'] as String,
      language: (p['language'] as String?) ?? 'en',
      preserveTasksOnLock: (j['preserve_tasks_on_lock'] as bool?) ?? false,
      lockoutGraceMinutes: (j['lockout_grace_minutes'] as int?) ?? 5,
      schedules: ((j['schedules'] as List?) ?? [])
          .map((s) => Schedule.fromJson(s as Map<String, dynamic>))
          .toList(),
      dailyLimits: ((j['daily_limits'] as List?) ?? [])
          .map((l) => DailyLimit.fromJson(l as Map<String, dynamic>))
          .toList(),
      agentUsers: ((j['agent_users'] as List?) ?? [])
          .map((u) => AgentUser.fromJson(u as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Schedule {
  final String? id;
  final int dayOfWeek;
  final String startTime;
  final String endTime;

  const Schedule({
    this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
        id: j['id'] as String?,
        dayOfWeek: j['day_of_week'] as int,
        startTime: j['start_time'] as String,
        endTime: j['end_time'] as String,
      );

  Map<String, dynamic> toJson() => {
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
      };

  Schedule copyWith({int? dayOfWeek, String? startTime, String? endTime}) => Schedule(
        id: id,
        dayOfWeek: dayOfWeek ?? this.dayOfWeek,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
      );
}

class DailyLimit {
  final int dayOfWeek;
  final int? allowedMinutes;

  const DailyLimit({required this.dayOfWeek, this.allowedMinutes});

  factory DailyLimit.fromJson(Map<String, dynamic> j) => DailyLimit(
        dayOfWeek: j['day_of_week'] as int,
        allowedMinutes: j['allowed_minutes'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'day_of_week': dayOfWeek,
        'allowed_minutes': allowedMinutes ?? 0,
      };
}

class AgentUser {
  final String id;
  final String agentId;
  final String? profileId;
  final int localUid;
  final String localUsername;
  final String? displayName;
  final String status;

  const AgentUser({
    required this.id,
    required this.agentId,
    this.profileId,
    required this.localUid,
    required this.localUsername,
    this.displayName,
    required this.status,
  });

  factory AgentUser.fromJson(Map<String, dynamic> j) => AgentUser(
        id: j['id'] as String,
        agentId: j['agent_id'] as String,
        profileId: j['profile_id'] as String?,
        localUid: j['local_uid'] as int,
        localUsername: j['local_username'] as String,
        displayName: j['display_name'] as String?,
        status: (j['status'] as String?) ?? 'unmanaged',
      );
}

class ProfileStatus {
  final String profileId;
  final String displayName;
  final TodayStatus today;
  final List<AgentOnlineStatus> agents;

  const ProfileStatus({
    required this.profileId,
    required this.displayName,
    required this.today,
    required this.agents,
  });

  factory ProfileStatus.fromJson(Map<String, dynamic> j) {
    final p = j['profile'] as Map<String, dynamic>;
    return ProfileStatus(
      profileId: p['id'] as String,
      displayName: p['display_name'] as String,
      today: TodayStatus.fromJson(p['today'] as Map<String, dynamic>),
      agents: ((p['agents'] as List?) ?? [])
          .map((a) => AgentOnlineStatus.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TodayStatus {
  final String date;
  final int? limitMinutes;
  final int usedMinutes;
  final int adjustmentsMinutes;
  final int remainingMinutes;
  final String enforce;
  /// The server knows the parent lock (#28): it always sends `parent_lock`,
  /// null when not locked. Older servers omit the key.
  final bool parentLockSupported;
  final bool parentLocked;
  /// Unix time the parent lock ends (midnight), null = until unlocked.
  final int? parentLockUntil;

  const TodayStatus({
    required this.date,
    this.limitMinutes,
    required this.usedMinutes,
    required this.adjustmentsMinutes,
    required this.remainingMinutes,
    required this.enforce,
    this.parentLockSupported = false,
    this.parentLocked = false,
    this.parentLockUntil,
  });

  factory TodayStatus.fromJson(Map<String, dynamic> j) => TodayStatus(
        date: j['date'] as String,
        limitMinutes: j['limit_minutes'] as int?,
        usedMinutes: (j['used_minutes'] as int?) ?? 0,
        adjustmentsMinutes: (j['adjustments_minutes'] as int?) ?? 0,
        remainingMinutes: (j['remaining_minutes'] as int?) ?? 0,
        enforce: (j['enforce'] as String?) ?? 'allow',
        parentLockSupported: j.containsKey('parent_lock'),
        parentLocked: j['parent_lock'] != null,
        parentLockUntil: (j['parent_lock'] as Map?)?['until'] as int?,
      );
}

int unlockAdjustmentFor(int adjustmentsMinutes) =>
    adjustmentsMinutes < 0 ? -adjustmentsMinutes : 0;

class AgentOnlineStatus {
  final String agentId;
  final String agentName;
  final String localUsername;
  final bool online;
  final int usedTodayMinutes;

  const AgentOnlineStatus({
    required this.agentId,
    required this.agentName,
    required this.localUsername,
    required this.online,
    required this.usedTodayMinutes,
  });

  factory AgentOnlineStatus.fromJson(Map<String, dynamic> j) => AgentOnlineStatus(
        agentId: j['agent_id'] as String,
        agentName: (j['agent_name'] as String?) ?? '',
        localUsername: (j['local_username'] as String?) ?? '',
        online: (j['online'] as bool?) ?? false,
        usedTodayMinutes: (j['used_today_minutes'] as int?) ?? 0,
      );
}

class UsageEntry {
  final String date;
  final int usedMinutes;
  final int? limitMinutes;
  final int adjustmentsMinutes;

  const UsageEntry({
    required this.date,
    required this.usedMinutes,
    this.limitMinutes,
    required this.adjustmentsMinutes,
  });

  factory UsageEntry.fromJson(Map<String, dynamic> j) => UsageEntry(
        date: j['date'] as String,
        usedMinutes: (j['used_minutes'] as int?) ?? 0,
        limitMinutes: j['limit_minutes'] as int?,
        adjustmentsMinutes: (j['adjustments_minutes'] as int?) ?? 0,
      );
}

class Agent {
  final String id;
  final String machineId;
  final String displayName;
  final String hostname;
  final String timezone;
  final String status;
  final bool online;
  final int? lastSeenAt;
  final String? agentVersion;
  final int userCount;
  /// Only servers before the pairing-code check (Oct 2026) send the code itself.
  final String? pairingCode;
  /// Connected and waiting for approval; null on servers that predate the field.
  final bool? pairingRequested;
  final bool upgradeable;
  final bool? webFilterAvailable;

  const Agent({
    required this.id,
    required this.machineId,
    required this.displayName,
    required this.hostname,
    required this.timezone,
    required this.status,
    required this.online,
    this.lastSeenAt,
    this.agentVersion,
    required this.userCount,
    this.pairingCode,
    this.pairingRequested,
    this.upgradeable = false,
    this.webFilterAvailable,
  });

  factory Agent.fromJson(Map<String, dynamic> j) => Agent(
        id: j['id'] as String,
        machineId: (j['machine_id'] as String?) ?? '',
        displayName: (j['display_name'] as String?) ?? '',
        hostname: (j['hostname'] as String?) ?? '',
        timezone: (j['timezone'] as String?) ?? 'UTC',
        status: (j['status'] as String?) ?? 'unknown',
        online: (j['online'] as bool?) ?? false,
        lastSeenAt: j['last_seen_at'] as int?,
        agentVersion: j['agent_version'] as String?,
        userCount: (j['user_count'] as int?) ?? 0,
        pairingCode: j['pairing_code'] as String?,
        pairingRequested: j['pairing_requested'] as bool?,
        upgradeable: (j['upgradeable'] as bool?) ?? false,
        webFilterAvailable: j['web_filter_available'] as bool?,
      );

  String get name => displayName.isNotEmpty ? displayName : hostname;
}

class BlockedDomain {
  final String id;
  final String domain;
  final bool enabled;

  const BlockedDomain({required this.id, required this.domain, required this.enabled});

  factory BlockedDomain.fromJson(Map<String, dynamic> j) => BlockedDomain(
        id: j['id'] as String,
        domain: j['domain'] as String,
        enabled: (j['enabled'] as bool?) ?? false,
      );
}

// ── Apps (#27): per-child apps board, groups with limits, new-app approval ──

/// An app the child has used, with the group that holds it (null = no group,
/// i.e. allowed without limits).
class AppEntry {
  final String appId;
  final String name;
  final List<String> categories;
  final String? groupId;
  final int todaySeconds;

  const AppEntry({
    required this.appId,
    required this.name,
    this.categories = const [],
    this.groupId,
    this.todaySeconds = 0,
  });

  factory AppEntry.fromJson(Map<String, dynamic> j) => AppEntry(
        appId: j['app_id'] as String,
        name: (j['name'] as String?) ?? (j['app_id'] as String),
        categories: List<String>.from((j['categories'] as List?) ?? const []),
        groupId: j['group'] as String?,
        todaySeconds: (j['today_seconds'] as int?) ?? 0,
      );

  /// Toolkit/desktop categories that say nothing about what an app is for.
  static const _generic = {
    'GTK', 'GNOME', 'Qt', 'KDE', 'XFCE', 'X-GNOME-Utilities', 'X-XFCE',
    'Application', 'Utility', 'System', 'Settings',
  };

  /// Second line under the name: where it comes from, or what it is.
  String get subtitle {
    const sources = {
      'flatpak': 'Flatpak', 'snap': 'Snap', 'steam': 'Steam', 'wine': 'Windows (Wine)',
    };
    final source = sources[appId.split(':').first];
    if (source != null) return source;
    return categories.firstWhere((c) => !_generic.contains(c), orElse: () => '');
  }
}

class AppGroup {
  final String id;
  final String name;
  /// `games`, `browsers`, `tools`, `system` or `blocked` for the predefined groups.
  final String? builtin;
  final List<DailyLimit> limits;
  final int adjustmentToday;
  final int todaySeconds;

  const AppGroup({
    required this.id,
    required this.name,
    this.builtin,
    this.limits = const [],
    this.adjustmentToday = 0,
    this.todaySeconds = 0,
  });

  factory AppGroup.fromJson(Map<String, dynamic> j) => AppGroup(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? '',
        builtin: j['builtin'] as String?,
        limits: ((j['limits'] as List?) ?? const [])
            .map((l) => DailyLimit.fromJson(l as Map<String, dynamic>))
            .toList(),
        adjustmentToday: (j['adjustment_today'] as int?) ?? 0,
        todaySeconds: (j['today_seconds'] as int?) ?? 0,
      );

  /// Always blocked: the server refuses limits, extra time and deletion.
  bool get isBlocked => builtin == 'blocked';

  /// Has a daily limit on at least one day (an empty list = no limit).
  bool get hasLimit => limits.isNotEmpty;

  /// Allowed minutes on [weekday] (0 = Monday), null = no limit that day.
  int? limitOn(int weekday) {
    for (final l in limits) {
      if (l.dayOfWeek == weekday) return l.allowedMinutes;
    }
    return null;
  }
}

class AppsBoard {
  final String today;
  final int weekday;
  final List<AppEntry> apps;
  final List<AppGroup> groups;

  const AppsBoard({
    required this.today,
    required this.weekday,
    required this.apps,
    required this.groups,
  });

  factory AppsBoard.fromJson(Map<String, dynamic> j) => AppsBoard(
        today: (j['today'] as String?) ?? '',
        weekday: (j['weekday'] as int?) ?? 0,
        apps: ((j['apps'] as List?) ?? const [])
            .map((a) => AppEntry.fromJson(a as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        groups: ((j['groups'] as List?) ?? const [])
            .map((g) => AppGroup.fromJson(g as Map<String, dynamic>))
            .toList(),
      );

  AppGroup? get blockedGroup {
    for (final g in groups) {
      if (g.isBlocked) return g;
    }
    return null;
  }

  /// Apps whose group has a limit, the Blocked group aside. Groups without
  /// one (Tools, System, a Games group left unlimited) don't count.
  int get limitedCount {
    final limited = {for (final g in groups) if (g.hasLimit && !g.isBlocked) g.id};
    return apps.where((a) => limited.contains(a.groupId)).length;
  }

  List<AppEntry> appsIn(String? groupId) =>
      apps.where((a) => a.groupId == groupId).toList();

  AppEntry? app(String appId) {
    for (final a in apps) {
      if (a.appId == appId) return a;
    }
    return null;
  }
}

class AppApprovals {
  /// "Block new apps" is on.
  final bool enabled;
  /// Apps blocked as new that the parents haven't looked at yet.
  final Set<String> pending;

  const AppApprovals({required this.enabled, this.pending = const {}});

  factory AppApprovals.fromJson(Map<String, dynamic> j) => AppApprovals(
        enabled: (j['enabled'] as bool?) ?? false,
        pending: {
          for (final a in (j['apps'] as List?) ?? const [])
            if ((a as Map)['status'] == 'pending') a['app_id'] as String
        },
      );
}

/// A new app blocked on some child's computer, waiting for the parents.
class AppRequest {
  final String profileId;
  final String profileName;
  final String appId;
  final String name;
  /// When the child asked; a new ask for the same app notifies again.
  final int? requestedAt;

  const AppRequest({
    required this.profileId,
    required this.profileName,
    required this.appId,
    required this.name,
    this.requestedAt,
  });

  factory AppRequest.fromJson(Map<String, dynamic> j) => AppRequest(
        profileId: j['profile_id'] as String,
        profileName: (j['profile_name'] as String?) ?? '',
        appId: j['app_id'] as String,
        name: (j['name'] as String?) ?? (j['app_id'] as String),
        requestedAt: (j['requested_at'] as num?)?.toInt(),
      );
}

/// A child's request for more time today (#23), from `GET /time-requests`.
class TimeRequest {
  final String id;
  final String profileId;
  final String profileName;
  /// Null: more time on the computer; else for one app group.
  final String? groupId;
  final String? groupName;
  final String? groupBuiltin;
  final int minutes;

  const TimeRequest({
    required this.id,
    required this.profileId,
    required this.profileName,
    this.groupId,
    this.groupName,
    this.groupBuiltin,
    required this.minutes,
  });

  factory TimeRequest.fromJson(Map<String, dynamic> j) => TimeRequest(
        id: j['id'] as String,
        profileId: j['profile_id'] as String,
        profileName: (j['profile_name'] as String?) ?? '',
        groupId: j['group_id'] as String?,
        groupName: j['group_name'] as String?,
        groupBuiltin: j['group_builtin'] as String?,
        minutes: (j['minutes'] as num?)?.toInt() ?? 0,
      );
}
