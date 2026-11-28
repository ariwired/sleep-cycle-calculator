import 'package:flutter/material.dart';

import '../domain/sleep_quality.dart';
import '../domain/tiredness.dart';
import '../l10n/app_localizations.dart';

/// Formats a clock time using the locale and the 24 h preference in scope.
String formatTime(BuildContext context, DateTime time) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// "7h 30min", "9h", "45min".
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours == 0) return '${minutes}min';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}min';
}

/// Drops seconds and smaller units so results show clean minutes.
DateTime truncateToMinute(DateTime t) =>
    DateTime(t.year, t.month, t.day, t.hour, t.minute);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

extension TirednessLabel on Tiredness {
  String label(AppLocalizations l10n) => switch (this) {
    Tiredness.exhausted => l10n.tirednessExhausted,
    Tiredness.tired => l10n.tirednessTired,
    Tiredness.normal => l10n.tirednessNormal,
    Tiredness.notSleepy => l10n.tirednessNotSleepy,
  };
}

extension SleepQualityLabel on SleepQuality {
  String label(AppLocalizations l10n) => switch (this) {
    SleepQuality.ideal => l10n.qualityIdeal,
    SleepQuality.acceptable => l10n.qualityAcceptable,
    SleepQuality.poor => l10n.qualityPoor,
  };
}
