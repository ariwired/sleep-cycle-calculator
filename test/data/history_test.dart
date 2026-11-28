import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_cycle_calculator/data/csv_export.dart';
import 'package:sleep_cycle_calculator/data/history.dart';
import 'package:sleep_cycle_calculator/data/sleep_stats.dart';
import 'package:sleep_cycle_calculator/domain/calc_mode.dart';
import 'package:sleep_cycle_calculator/domain/sleep_calculator.dart';
import 'package:sleep_cycle_calculator/domain/sleep_quality.dart';
import 'package:sleep_cycle_calculator/domain/tiredness.dart';

SleepEntry night(
  String id,
  DateTime bed,
  Duration asleep, {
  int latency = 15,
  String note = '',
}) => SleepEntry(
  id: id,
  bedtime: bed,
  wakeTime: bed.add(Duration(minutes: latency)).add(asleep),
  fallAsleepMinutes: latency,
  cycleMinutes: 90,
  tiredness: Tiredness.normal,
  note: note,
);

void main() {
  Future<HistoryRepository> repo([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return HistoryRepository(await SharedPreferences.getInstance());
  }

  group('SleepEntry', () {
    test('fromOption keeps the option times and latency', () {
      final option = const SleepCalculator()
          .wakeTimesFor(
            bedtime: DateTime(2026, 1, 10, 22, 0),
            tiredness: Tiredness.tired,
          )
          .last;
      final e = SleepEntry.fromOption(
        option,
        cycleMinutes: 90,
        tiredness: Tiredness.tired,
      );
      expect(e.bedtime, DateTime(2026, 1, 10, 22, 0));
      expect(e.wakeTime, DateTime(2026, 1, 11, 7, 10));
      expect(e.fallAsleepMinutes, 10);
      expect(e.sleepDuration, const Duration(hours: 9));
      expect(e.cycles, 6);
      expect(e.quality, SleepQuality.ideal);
    });

    test('json round-trip', () {
      final e = night(
        'a',
        DateTime(2026, 1, 10, 23, 0),
        const Duration(hours: 7, minutes: 30),
        note: 'café às 18h',
      );
      expect(SleepEntry.fromJson(jsonDecode(jsonEncode(e.toJson()))), e);
    });

    test('fromJson rejects malformed data', () {
      expect(SleepEntry.fromJson('nope'), isNull);
      expect(SleepEntry.fromJson({'bedtime': 'x'}), isNull);
      expect(
        SleepEntry.fromJson({
          'bedtime': '2026-01-11T07:00:00.000',
          'wakeTime': '2026-01-10T23:00:00.000',
          'fallAsleepMinutes': 15,
          'cycleMinutes': 90,
        }),
        isNull,
        reason: 'wake before bed',
      );
    });

    test('edited times give fractional cycles and never negative sleep', () {
      final e = night('a', DateTime(2026, 1, 10, 23, 0), Duration.zero);
      expect(e.copyWith(fallAsleepMinutes: 60).sleepDuration, Duration.zero);
      final edited = e.copyWith(wakeTime: DateTime(2026, 1, 11, 6, 0));
      expect(edited.sleepDuration, const Duration(hours: 6, minutes: 45));
      expect(edited.cycles, 4.5);
    });
  });

  group('GenerationEntry', () {
    test('rebuilds the same options', () {
      final g = GenerationEntry(
        id: 'g',
        createdAt: DateTime(2026, 1, 10, 22, 0),
        mode: CalcMode.bedtime,
        time: DateTime(2026, 1, 11, 7, 0),
        tiredness: Tiredness.normal,
        cycleMinutes: 90,
      );
      // 6 cycles would need bed at 21:45, before createdAt.
      expect(g.options().map((o) => o.cycles), [5, 4, 3, 2, 1]);
      final copy = GenerationEntry.fromJson(
        jsonDecode(jsonEncode(g.toJson())),
      )!;
      expect(copy.options(), g.options());
    });
  });

  group('HistoryController', () {
    test('persists, sorts newest first and edits', () async {
      final r = await repo();
      final c = HistoryController(r);
      await c.addSleep(
        night('old', DateTime(2026, 1, 1, 23), const Duration(hours: 7)),
      );
      await c.addSleep(
        night('new', DateTime(2026, 1, 5, 23), const Duration(hours: 6)),
      );
      expect(c.sleep.map((e) => e.id), ['new', 'old']);

      await c.upsertSleep(c.sleep.first.copyWith(note: 'edited'));
      expect(HistoryController(r).sleep.first.note, 'edited');
    });

    test('remove, clear and restore (undo)', () async {
      final c = HistoryController(await repo());
      final a = night('a', DateTime(2026, 1, 1, 23), const Duration(hours: 7));
      final b = night('b', DateTime(2026, 1, 2, 23), const Duration(hours: 7));
      await c.addSleep(a);
      await c.addSleep(b);

      await c.removeSleep('a');
      expect(c.sleep.map((e) => e.id), ['b']);
      await c.restoreSleep([a]);
      expect(c.sleep.map((e) => e.id), ['b', 'a']);

      final backup = c.sleep;
      await c.clearSleep();
      expect(c.sleep, isEmpty);
      await c.restoreSleep(backup);
      await c.restoreSleep(backup); // no duplicates
      expect(c.sleep.length, 2);
    });

    test('generation history is capped', () async {
      final c = HistoryController(await repo());
      for (var i = 0; i < HistoryController.maxGenerations + 5; i++) {
        await c.addGeneration(
          GenerationEntry(
            id: '$i',
            createdAt: DateTime(2026, 1, 1).add(Duration(minutes: i)),
            mode: CalcMode.wakeUp,
            time: DateTime(2026, 1, 1, 22),
            tiredness: Tiredness.normal,
            cycleMinutes: 90,
          ),
        );
      }
      expect(c.generations.length, HistoryController.maxGenerations);
      expect(c.generations.first.id, '${HistoryController.maxGenerations + 4}');
    });

    test('corrupted storage loads as empty instead of crashing', () async {
      final c = HistoryController(
        await repo({
          'sleep_history_v1': '{not json',
          'generation_history_v1': '[1, "x", {"createdAt": "bad"}]',
        }),
      );
      expect(c.sleep, isEmpty);
      expect(c.generations, isEmpty);
    });
  });

  group('CSV', () {
    test('escapes quotes, commas and newlines', () {
      expect(csvField('a,b'), '"a,b"');
      expect(csvField('say "hi"'), '"say ""hi"""');
      expect(csvField('line1\nline2'), '"line1\nline2"');
      expect(csvField(null), '');
    });

    test('neutralizes spreadsheet formulas (CSV injection)', () {
      expect(
        csvField('=HYPERLINK("http://x")'),
        '"\'=HYPERLINK(""http://x"")"',
      );
      expect(csvField('+1'), "'+1");
      expect(csvField('-2'), "'-2");
      expect(csvField('@SUM(A1)'), "'@SUM(A1)");
      expect(csvField('normal note'), 'normal note');
    });

    test('sleep history CSV has a header and one row per night', () {
      final csv = sleepHistoryToCsv([
        night('b', DateTime(2026, 1, 2, 23, 0), const Duration(hours: 6)),
        night(
          'a',
          DateTime(2026, 1, 1, 22, 30),
          const Duration(hours: 7, minutes: 30),
          note: 'ok, rested',
        ),
      ]);
      expect(csv.startsWith(csvBom), isTrue);
      final lines = csv.substring(1).trim().split('\r\n');
      expect(lines, hasLength(3));
      expect(lines[0], startsWith('bed_date,bedtime,fall_asleep_min'));
      expect(
        lines[1],
        '2026-01-01,22:30,15,2026-01-02,06:15,450,7.50,5.0,90,ideal,normal,'
        '"ok, rested"',
      );
      expect(lines[2], contains(',acceptable,'));
    });

    test('generation CSV lists the options', () {
      final csv = generationsToCsv([
        GenerationEntry(
          id: 'g',
          createdAt: DateTime(2026, 1, 10, 22, 0),
          mode: CalcMode.wakeUp,
          time: DateTime(2026, 1, 10, 22, 0),
          tiredness: Tiredness.normal,
          cycleMinutes: 90,
        ),
      ]);
      final row = csv.substring(1).trim().split('\r\n')[1];
      expect(row, startsWith('2026-01-10 22:00,wakeUp,2026-01-10 22:00,,,'));
      expect(row, endsWith('1:23:45 2:01:15 3:02:45 4:04:15 5:05:45 6:07:15'));
    });

    test('file name', () {
      expect(
        csvFileName('sleep-history', DateTime(2026, 3, 4)),
        'sleep-history-2026-03-04.csv',
      );
    });
  });

  group('SleepStats', () {
    test('average, goal and quality counts', () {
      final s = SleepStats.of([
        night('a', DateTime(2026, 1, 1, 23), const Duration(hours: 8)),
        night('b', DateTime(2026, 1, 2, 23), const Duration(hours: 6)),
        night('c', DateTime(2026, 1, 3, 23), const Duration(hours: 4)),
      ]);
      expect(s.count, 3);
      expect(s.averageSleep, const Duration(hours: 6));
      expect(s.nightsMeetingGoal, 1);
      expect(s.qualityCounts, {
        SleepQuality.ideal: 1,
        SleepQuality.acceptable: 1,
        SleepQuality.poor: 1,
      });
    });

    test('average bedtime wraps around midnight', () {
      expect(
        averageClockMinutes([
          DateTime(2026, 1, 1, 23, 30),
          DateTime(2026, 1, 3, 0, 30),
        ]),
        0,
      );
      expect(
        averageClockMinutes([
          DateTime(2026, 1, 1, 22, 0),
          DateTime(2026, 1, 2, 23, 0),
        ]),
        22 * 60 + 30,
      );
      expect(averageClockMinutes([]), isNull);
    });

    test('empty list', () {
      final s = SleepStats.of([]);
      expect(s.averageSleep, Duration.zero);
      expect(s.averageBedtimeMinutes, isNull);
    });
  });
}
