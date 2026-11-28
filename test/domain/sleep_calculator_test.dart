import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_cycle_calculator/domain/sleep_calculator.dart';
import 'package:sleep_cycle_calculator/domain/sleep_quality.dart';
import 'package:sleep_cycle_calculator/domain/tiredness.dart';

void main() {
  const calc = SleepCalculator();

  group('wakeTimesFor', () {
    test('returns 6 options from 1 to 6 cycles of 90 min', () {
      final bed = DateTime(2026, 1, 10, 22, 0);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.normal,
      );

      expect(options.map((o) => o.cycles), [1, 2, 3, 4, 5, 6]);
      // 22:00 + 15 min to fall asleep = 22:15.
      expect(options.first.wakeTime, DateTime(2026, 1, 10, 23, 45));
      expect(options.last.wakeTime, DateTime(2026, 1, 11, 7, 15));
      expect(options.last.sleepDuration, const Duration(hours: 9));
    });

    test('crosses midnight correctly', () {
      final bed = DateTime(2026, 1, 10, 23, 30);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.normal,
      );
      // 23:30 + 15 = 23:45; + 5 × 90 min = 07:15 next day.
      expect(options[4].wakeTime, DateTime(2026, 1, 11, 7, 15));
    });

    test('crosses month and year boundaries', () {
      final bed = DateTime(2026, 12, 31, 23, 0);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.exhausted,
      );
      expect(options.last.wakeTime, DateTime(2027, 1, 1, 8, 5));
    });

    test('each tiredness level shifts the fall-asleep time', () {
      final bed = DateTime(2026, 1, 10, 22, 0);
      final expected = {
        Tiredness.exhausted: DateTime(2026, 1, 10, 23, 35),
        Tiredness.tired: DateTime(2026, 1, 10, 23, 40),
        Tiredness.normal: DateTime(2026, 1, 10, 23, 45),
        Tiredness.notSleepy: DateTime(2026, 1, 11, 0, 0),
      };
      expected.forEach((tiredness, firstWake) {
        final options = calc.wakeTimesFor(bedtime: bed, tiredness: tiredness);
        expect(options.first.wakeTime, firstWake, reason: tiredness.name);
        expect(
          options.first.fallAsleepAt,
          bed.add(Duration(minutes: tiredness.fallAsleepMinutes)),
        );
      });
    });

    test('respects a custom cycle length', () {
      const custom = SleepCalculator(cycleLength: Duration(minutes: 100));
      final options = custom.wakeTimesFor(
        bedtime: DateTime(2026, 1, 10, 22, 0),
        tiredness: Tiredness.normal,
      );
      expect(options.first.wakeTime, DateTime(2026, 1, 10, 23, 55));
    });

    test('wakeBefore filters out options that end too late', () {
      final bed = DateTime(2026, 1, 10, 23, 0);
      final limit = nextOccurrence(hour: 6, minute: 0, after: bed);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.normal,
        wakeBefore: limit,
      );
      // Asleep at 23:15 → 4 cycles end at 05:15, 5 cycles at 06:45.
      expect(options.map((o) => o.cycles), [1, 2, 3, 4]);
      expect(SleepCalculator.best(options)!.wakeTime,
          DateTime(2026, 1, 11, 5, 15));
    });

    test('wakeBefore exactly on a cycle end is included', () {
      final bed = DateTime(2026, 1, 10, 23, 0);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.normal,
        wakeBefore: DateTime(2026, 1, 11, 6, 45),
      );
      expect(SleepCalculator.best(options)!.cycles, 5);
    });

    test('returns empty list when no cycle fits the window', () {
      final bed = DateTime(2026, 1, 10, 23, 0);
      final options = calc.wakeTimesFor(
        bedtime: bed,
        tiredness: Tiredness.normal,
        wakeBefore: DateTime(2026, 1, 11, 0, 0),
      );
      expect(options, isEmpty);
      expect(SleepCalculator.best(options), isNull);
    });
  });

  group('bedtimesFor', () {
    test('returns bedtimes from 6 down to 1 cycle', () {
      final wake = DateTime(2026, 1, 11, 7, 0);
      final options = calc.bedtimesFor(
        wakeTime: wake,
        tiredness: Tiredness.normal,
      );
      expect(options.map((o) => o.cycles), [6, 5, 4, 3, 2, 1]);
      // 07:00 − 9 h = 22:00, − 15 min to fall asleep = 21:45.
      expect(options.first.bedtime, DateTime(2026, 1, 10, 21, 45));
      expect(options.first.fallAsleepAt, DateTime(2026, 1, 10, 22, 0));
      expect(options.last.bedtime, DateTime(2026, 1, 11, 5, 15));
      expect(options.every((o) => o.wakeTime == wake), isTrue);
    });

    test('notBefore drops bedtimes that already passed', () {
      final wake = DateTime(2026, 1, 11, 7, 0);
      final options = calc.bedtimesFor(
        wakeTime: wake,
        tiredness: Tiredness.normal,
        notBefore: DateTime(2026, 1, 10, 23, 0),
      );
      // 5 cycles → bed 23:15; 6 cycles → 21:45 (already passed).
      expect(options.map((o) => o.cycles), [5, 4, 3, 2, 1]);
    });

    test('bedtime and wake time are consistent with wakeTimesFor', () {
      final wake = DateTime(2026, 1, 11, 6, 30);
      for (final tiredness in Tiredness.values) {
        for (final option in calc.bedtimesFor(
          wakeTime: wake,
          tiredness: tiredness,
        )) {
          final forward = calc.wakeTimesFor(
            bedtime: option.bedtime,
            tiredness: tiredness,
          );
          expect(forward[option.cycles - 1].wakeTime, wake);
        }
      }
    });
  });

  group('quality classification', () {
    test('with 90 min cycles: 5–6 ideal, 4 acceptable, 1–3 poor', () {
      final options = calc.wakeTimesFor(
        bedtime: DateTime(2026, 1, 10, 22, 0),
        tiredness: Tiredness.normal,
      );
      expect(options.map((o) => o.quality), [
        SleepQuality.poor,
        SleepQuality.poor,
        SleepQuality.poor,
        SleepQuality.acceptable,
        SleepQuality.ideal,
        SleepQuality.ideal,
      ]);
    });

    test('thresholds are based on hours of sleep', () {
      expect(
        SleepQuality.fromSleepDuration(const Duration(hours: 7)),
        SleepQuality.ideal,
      );
      expect(
        SleepQuality.fromSleepDuration(const Duration(hours: 6, minutes: 59)),
        SleepQuality.acceptable,
      );
      expect(
        SleepQuality.fromSleepDuration(const Duration(hours: 6)),
        SleepQuality.acceptable,
      );
      expect(
        SleepQuality.fromSleepDuration(const Duration(hours: 5, minutes: 59)),
        SleepQuality.poor,
      );
    });
  });

  group('nextOccurrence', () {
    test('later today', () {
      expect(
        nextOccurrence(
          hour: 23,
          minute: 0,
          after: DateTime(2026, 1, 10, 22, 0),
        ),
        DateTime(2026, 1, 10, 23, 0),
      );
    });

    test('tomorrow when the time already passed', () {
      expect(
        nextOccurrence(hour: 6, minute: 0, after: DateTime(2026, 1, 10, 23, 0)),
        DateTime(2026, 1, 11, 6, 0),
      );
    });

    test('same minute counts as tomorrow', () {
      expect(
        nextOccurrence(hour: 6, minute: 0, after: DateTime(2026, 1, 10, 6, 0)),
        DateTime(2026, 1, 11, 6, 0),
      );
    });
  });

  group('upcomingTime', () {
    final now = DateTime(2026, 1, 10, 22, 0, 30);

    test('current minute means now', () {
      expect(
        upcomingTime(hour: 22, minute: 0, reference: now),
        DateTime(2026, 1, 10, 22, 0),
      );
    });

    test('later today', () {
      expect(
        upcomingTime(hour: 23, minute: 30, reference: now),
        DateTime(2026, 1, 10, 23, 30),
      );
    });

    test('after midnight means tomorrow', () {
      expect(
        upcomingTime(hour: 0, minute: 30, reference: now),
        DateTime(2026, 1, 11, 0, 30),
      );
    });
  });

  group('Tiredness', () {
    test('fall-asleep minutes match the README', () {
      expect(Tiredness.values.map((t) => t.fallAsleepMinutes), [
        5,
        10,
        15,
        30,
      ]);
    });

    test('only exhausted suggests sleep deprivation (< 8 min)', () {
      expect(
        Tiredness.values.where((t) => t.suggestsSleepDeprivation),
        [Tiredness.exhausted],
      );
    });

    test('fromName falls back for unknown values', () {
      expect(Tiredness.fromName('tired'), Tiredness.tired);
      expect(Tiredness.fromName('nope'), Tiredness.normal);
      expect(Tiredness.fromName(null), Tiredness.normal);
    });
  });
}
