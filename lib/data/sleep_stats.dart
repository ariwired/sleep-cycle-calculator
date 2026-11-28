import '../domain/sleep_quality.dart';
import 'history.dart';

/// Summary numbers for a set of nights.
class SleepStats {
  SleepStats._({
    required this.count,
    required this.averageSleep,
    required this.nightsMeetingGoal,
    required this.averageBedtimeMinutes,
    required this.qualityCounts,
  });

  factory SleepStats.of(List<SleepEntry> entries) {
    final counts = {for (final q in SleepQuality.values) q: 0};
    for (final e in entries) {
      counts[e.quality] = counts[e.quality]! + 1;
    }
    final totalMinutes = entries.fold<int>(
      0,
      (sum, e) => sum + e.sleepDuration.inMinutes,
    );
    return SleepStats._(
      count: entries.length,
      averageSleep: entries.isEmpty
          ? Duration.zero
          : Duration(minutes: (totalMinutes / entries.length).round()),
      nightsMeetingGoal: counts[SleepQuality.ideal]!,
      averageBedtimeMinutes: averageClockMinutes([
        for (final e in entries) e.bedtime,
      ]),
      qualityCounts: counts,
    );
  }

  final int count;
  final Duration averageSleep;

  /// Nights with 7 h or more of sleep.
  final int nightsMeetingGoal;

  /// Average bedtime as minutes after midnight, or `null` if no data.
  final int? averageBedtimeMinutes;
  final Map<SleepQuality, int> qualityCounts;
}

/// Average clock time of [times] in minutes after midnight (0–1439).
///
/// Bedtimes straddle midnight (23:30 and 00:30 should average to 00:00, not
/// noon), so minutes are measured from noon before averaging.
int? averageClockMinutes(List<DateTime> times) {
  if (times.isEmpty) return null;
  const noon = 12 * 60;
  const day = 24 * 60;
  final sum = times.fold<int>(
    0,
    (s, t) => s + ((t.hour * 60 + t.minute - noon) % day),
  );
  return ((sum / times.length).round() + noon) % day;
}
