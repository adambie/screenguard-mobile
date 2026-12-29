import 'package:flutter/material.dart';
import 'l10n.dart';

String formatMinutes(int minutes) {
  if (minutes <= 0) return '0m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

String formatTimeAgo(int? unixSeconds) {
  if (unixSeconds == null) return 'never';
  final dt = DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000);
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${dt.day}/${dt.month}';
}

String timeOfDayToString(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay stringToTimeOfDay(String s) {
  final parts = s.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _dayNamesFull = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String dayName(int dow) => _dayNames[dow.clamp(0, 6)];
String dayNameFull(int dow) => _dayNamesFull[dow.clamp(0, 6)];

Color profileColor(String name) {
  const colors = [
    Color(0xFF4285F4),
    Color(0xFF34A853),
    Color(0xFFEA4335),
    Color(0xFF9C27B0),
    Color(0xFF00897B),
    Color(0xFFFF7043),
    Color(0xFF1E88E5),
    Color(0xFF607D8B),
  ];
  return colors[name.hashCode.abs() % colors.length];
}

/// One-line summary of a per-weekday setting: consecutive days with the same
/// label merge, e.g. "Mon–Fri 2h · Sat–Sun 3h". Days whose label is null are
/// left out. [labels] is indexed by day_of_week (0 = Monday).
String summarizeWeek(List<String?> labels, String Function(int) dayShort) {
  final parts = <String>[];
  var i = 0;
  while (i < 7) {
    final label = labels[i];
    var j = i;
    while (j + 1 < 7 && labels[j + 1] == label) {
      j++;
    }
    if (label != null) {
      final days = i == j ? dayShort(i) : '${dayShort(i)}–${dayShort(j)}';
      parts.add('$days $label');
    }
    i = j + 1;
  }
  return parts.join(' · ');
}

final _domainRe = RegExp(
    r'^(?=.{1,253}$)([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z0-9-]{2,63}$');

/// What a parent types or pastes → a bare domain, like the web UI does:
/// 'https://www.TikTok.com/@x' → 'tiktok.com'. Subdomains are blocked with it,
/// so 'www.' adds nothing. Null if it isn't a domain.
String? cleanDomain(String text) {
  var d = text.trim().toLowerCase();
  d = d.replaceFirst(RegExp(r'^[a-z][a-z0-9+.-]*://'), '');
  d = d.split(RegExp(r'[/?#]')).first;
  d = d.split('@').last.split(':').first;
  d = d.replaceAll(RegExp(r'^\.+|\.+$'), '');
  if (d.startsWith('www.')) d = d.substring(4);
  return _domainRe.hasMatch(d) ? d : null;
}

/// An app group's name in the app's language: the five built-in groups keep
/// their translated names until the parent renames them.
String builtinGroupLabel(AppLocalizations l, String? builtin, String name) {
  const defaults = {
    'games': 'Games',
    'browsers': 'Web browsers',
    'tools': 'Tools',
    'system': 'System',
    'blocked': 'Blocked',
  };
  if (builtin != null && defaults[builtin] == name) {
    return switch (builtin) {
      'games' => l.groupGames,
      'browsers' => l.groupBrowsers,
      'tools' => l.groupTools,
      'system' => l.groupSystem,
      _ => l.blocked,
    };
  }
  return name;
}

/// "Ola asks for 15 more minutes on the computer" / "… of Games".
String timeRequestText(AppLocalizations l, String child, int minutes,
        {String? groupBuiltin, String? groupName, bool hasGroup = false}) =>
    hasGroup
        ? l.asksMoreGroup(child, minutes, builtinGroupLabel(l, groupBuiltin, groupName ?? ''))
        : l.asksMoreComputer(child, minutes);
