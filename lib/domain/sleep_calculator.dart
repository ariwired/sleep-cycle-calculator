import 'sleep_quality.dart';
import 'tiredness.dart';

/// A single suggestion: going to bed at [bedtime] and waking up at [wakeTime]
/// after [cycles] full sleep cycles.
class SleepOption {
  const SleepOption({
    required this.bedtime,
    required this.fallAsleepAt,
    required this.wakeTime,
    required this.cycles,
  });

  /// When the user gets into bed.
  final DateTime bedtime;

  /// When the user is estimated to actually fall asleep.
  final DateTime fallAsleepAt;

  /// When the user should wake up.
  final DateTime wakeTime;

  /// Number of complete sleep cycles between falling asleep and waking up.
  final int cycles;

  /// Time actually spent asleep (excludes the fall-asleep delay).
  Duration get sleepDuration => wakeTime.difference(fallAsleepAt);

  SleepQuality get quality => SleepQuality.fromSleepDuration(sleepDuration);

  @override
  bool operator ==(Object other) =>
      other is SleepOption &&
      other.bedtime == bedtime &&
      other.fallAsleepAt == fallAsleepAt &&
      other.wakeTime == wakeTime &&
      other.cycles == cycles;

  @override
  int get hashCode => Object.hash(bedtime, fallAsleepAt, wakeTime, cycles);

  @override
  String toString() =>
      'SleepOption(bed: $bedtime, wake: $wakeTime, cycles: $cycles)';
}

/// Pure sleep-cycle math. Has no Flutter dependency so it is easy to test.
class SleepCalculator {
  const SleepCalculator({
    this.cycleLength = defaultCycleLength,
    this.maxCycles = defaultMaxCycles,
  }) : assert(maxCycles > 0);

  /// Average adult sleep cycle length (StatPearls: ~90 minutes).
  static const Duration defaultCycleLength = Duration(minutes: 90);

  /// Shortest and longest cycle length the user may configure.
  static const int minCycleMinutes = 80;
  static const int maxCycleMinutes = 120;

  /// A typical night has 4–6 cycles; we offer from 1 up to 6.
  static const int defaultMaxCycles = 6;

  final Duration cycleLength;
  final int maxCycles;

  /// "If I go to bed at [bedtime], when should I wake up?"
  ///
  /// Returns options ordered by number of cycles (1 → [maxCycles]).
  /// When [wakeBefore] is given, only options waking up at or before it are
  /// returned. Use [nextOccurrence] to turn a clock time into [wakeBefore].
  List<SleepOption> wakeTimesFor({
    required DateTime bedtime,
    required Tiredness tiredness,
    DateTime? wakeBefore,
  }) {
    final fallAsleepAt = bedtime.add(tiredness.fallAsleepDelay);
    return [
          for (var cycles = 1; cycles <= maxCycles; cycles++)
            SleepOption(
              bedtime: bedtime,
              fallAsleepAt: fallAsleepAt,
              wakeTime: fallAsleepAt.add(cycleLength * cycles),
              cycles: cycles,
            ),
        ]
        .where((o) => wakeBefore == null || !o.wakeTime.isAfter(wakeBefore))
        .toList();
  }

  /// "If I need to wake up at [wakeTime], when should I go to bed?"
  ///
  /// Returns options ordered from the most cycles (earliest bedtime) to the
  /// fewest. When [notBefore] is given (usually "now"), bedtimes earlier than
  /// it are dropped because they are no longer possible.
  List<SleepOption> bedtimesFor({
    required DateTime wakeTime,
    required Tiredness tiredness,
    DateTime? notBefore,
  }) {
    return [
          for (var cycles = maxCycles; cycles >= 1; cycles--)
            _bedtimeOption(wakeTime, tiredness, cycles),
        ]
        .where((o) => notBefore == null || !o.bedtime.isBefore(notBefore))
        .toList();
  }

  SleepOption _bedtimeOption(DateTime wakeTime, Tiredness tiredness, int n) {
    final fallAsleepAt = wakeTime.subtract(cycleLength * n);
    return SleepOption(
      bedtime: fallAsleepAt.subtract(tiredness.fallAsleepDelay),
      fallAsleepAt: fallAsleepAt,
      wakeTime: wakeTime,
      cycles: n,
    );
  }

  /// The option with the most sleep among [options], or `null` if empty.
  static SleepOption? best(List<SleepOption> options) {
    if (options.isEmpty) return null;
    return options.reduce((a, b) => b.cycles > a.cycles ? b : a);
  }
}

/// The first moment strictly after [after] whose clock reads [hour]:[minute].
///
/// Used to turn a time picked on a clock (e.g. "wake me before 06:30") into a
/// concrete date, handling the midnight crossover: if it is 23:00 now, 06:30
/// means tomorrow; if it is 01:00, it means today.
DateTime nextOccurrence({
  required int hour,
  required int minute,
  required DateTime after,
}) {
  var candidate = DateTime(after.year, after.month, after.day, hour, minute);
  if (!candidate.isAfter(after)) {
    candidate = DateTime(after.year, after.month, after.day + 1, hour, minute);
  }
  return candidate;
}

/// [hour]:[minute] on the same calendar day as [reference], or the next day
/// if that moment has already passed by more than [grace].
///
/// Used for the bedtime picker: picking 23:00 at 22:00 means today, picking
/// 00:30 at 22:00 means tomorrow, and picking the current minute means now.
DateTime upcomingTime({
  required int hour,
  required int minute,
  required DateTime reference,
  Duration grace = const Duration(minutes: 1),
}) {
  final today = DateTime(
    reference.year,
    reference.month,
    reference.day,
    hour,
    minute,
  );
  if (today.isBefore(reference.subtract(grace))) {
    return DateTime(
      reference.year,
      reference.month,
      reference.day + 1,
      hour,
      minute,
    );
  }
  return today;
}
