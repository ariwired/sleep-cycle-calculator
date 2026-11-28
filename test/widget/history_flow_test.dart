import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_cycle_calculator/app.dart';
import 'package:sleep_cycle_calculator/data/history.dart';
import 'package:sleep_cycle_calculator/data/settings.dart';
import 'package:sleep_cycle_calculator/domain/calc_mode.dart';
import 'package:sleep_cycle_calculator/domain/tiredness.dart';

import 'fakes.dart';

void main() {
  late SettingsController settings;
  late HistoryController history;
  late FakeExporter exporter;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsController(SettingsRepository(prefs));
    history = HistoryController(HistoryRepository(prefs));
    exporter = FakeExporter();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size? size,
    double dpr = 1,
  }) async {
    tester.view.physicalSize = size ?? const Size(900, 2600);
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SleepCycleApp(
        settings: settings,
        history: history,
        alarmLauncher: FakeAlarmLauncher(),
        exporter: exporter,
        clock: fixedNow,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) =>
      tap(tester, find.byType(BackButton));

  SleepEntry sampleNight(String id, int day, int hours) => SleepEntry(
    id: id,
    bedtime: DateTime(2026, 1, day, 23, 0),
    wakeTime: DateTime(2026, 1, day + 1, 7 - (8 - hours), 15),
    fallAsleepMinutes: 15,
    cycleMinutes: 90,
    tiredness: Tiredness.normal,
  );

  testWidgets('calculate → saved in generation history → reopen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('calculateButton')));
    expect(history.generations, hasLength(1));
    await back(tester);

    await tap(tester, find.text('History'));
    expect(find.text('Calculation history'), findsOneWidget);
    expect(find.text('Bed at 10:00 PM'), findsOneWidget);
    expect(find.textContaining('Best: 7:15 AM (6 cycles)'), findsOneWidget);

    await tap(tester, find.text('Bed at 10:00 PM'));
    expect(find.text('Wake up at'), findsOneWidget);
    expect(find.text('7:15 AM'), findsOneWidget);
  });

  testWidgets('select an option → add to sleep log → appears with chart', (
    tester,
  ) async {
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('calculateButton')));

    final add = find.byKey(const Key('addToHistoryButton'));
    expect(tester.widget<ButtonStyleButton>(add).onPressed, isNull);

    await tap(tester, find.byKey(const ValueKey('option-5')));
    expect(tester.widget<ButtonStyleButton>(add).onPressed, isNotNull);
    await tap(tester, add);
    expect(find.text('Added to sleep log'), findsWidgets);
    expect(tester.widget<ButtonStyleButton>(add).onPressed, isNull);

    expect(history.sleep, hasLength(1));
    final saved = history.sleep.single;
    expect(saved.bedtime, DateTime(2026, 1, 10, 22, 0));
    expect(saved.wakeTime, DateTime(2026, 1, 11, 5, 45));

    await back(tester);
    await tap(tester, find.text('Sleep log').last);
    expect(find.byKey(const Key('sleepChart')), findsOneWidget);
    expect(find.text('7h 30min'), findsWidgets); // average stat
    expect(find.text('1 of 1'), findsOneWidget);

    // Tooltip on tap.
    await tap(tester, find.byKey(const Key('sleepChart')));
    expect(find.textContaining('Ideal'), findsWidgets);
  });

  testWidgets('edit a night: change the note and wake time is kept', (
    tester,
  ) async {
    await history.addSleep(sampleNight('n1', 5, 8));
    await pumpApp(tester);
    await tap(tester, find.text('Sleep log').last);

    await tap(tester, find.byIcon(Icons.edit_outlined));
    expect(find.text('Edit night'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('noteField')), 'late coffee');
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('saveNightButton')));

    expect(history.sleep.single.note, 'late coffee');
    expect(history.sleep.single.id, 'n1');
    expect(find.textContaining('late coffee'), findsOneWidget);
  });

  testWidgets('add a night manually with the + button', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Sleep log').last);
    expect(find.text('No nights logged yet'), findsOneWidget);

    await tap(tester, find.byKey(const Key('addNightButton')));
    // Defaults: last night 23:00 → 07:00, normal (15 min) = 7h 45min.
    expect(find.text('7h 45min of sleep'), findsOneWidget);
    await tap(tester, find.byKey(const Key('saveNightButton')));

    expect(history.sleep, hasLength(1));
    expect(history.sleep.single.bedtime, DateTime(2026, 1, 9, 23, 0));
    expect(history.sleep.single.wakeTime, DateTime(2026, 1, 10, 7, 0));
  });

  testWidgets('delete a night from the editor', (tester) async {
    await history.addSleep(sampleNight('n1', 5, 8));
    await pumpApp(tester);
    await tap(tester, find.text('Sleep log').last);
    await tap(tester, find.byIcon(Icons.edit_outlined));
    await tap(tester, find.byKey(const Key('deleteNightButton')));
    await tap(tester, find.byKey(const Key('confirmButton')));
    expect(history.sleep, isEmpty);
    expect(find.text('No nights logged yet'), findsOneWidget);
  });

  testWidgets('swipe to delete a night, then undo', (tester) async {
    await history.addSleep(sampleNight('n1', 5, 8));
    await pumpApp(tester);
    await tap(tester, find.text('Sleep log').last);

    await tester.drag(
      find.byKey(const ValueKey('dismiss-n1')),
      const Offset(-800, 0),
    );
    await tester.pumpAndSettle();
    expect(history.sleep, isEmpty);

    await tap(tester, find.text('Undo'));
    expect(history.sleep.single.id, 'n1');
  });

  testWidgets('export CSV and clear history (with confirmation + undo)', (
    tester,
  ) async {
    await history.addSleep(sampleNight('n1', 5, 8));
    await history.addSleep(sampleNight('n2', 6, 6));
    await pumpApp(tester);
    await tap(tester, find.text('Sleep log').last);

    await tap(tester, find.byKey(const Key('historyMenu')));
    await tap(tester, find.text('Export CSV'));
    expect(exporter.exports, hasLength(1));
    final (name, content) = exporter.exports.single;
    expect(name, 'sleep-history-2026-01-10.csv');
    expect(content.trim().split('\r\n'), hasLength(3));

    await tap(tester, find.byKey(const Key('historyMenu')));
    await tap(tester, find.text('Clear history'));
    expect(find.text('Clear sleep log?'), findsOneWidget);
    await tap(tester, find.byKey(const Key('confirmButton')));
    expect(history.sleep, isEmpty);

    await tap(tester, find.text('Undo'));
    expect(history.sleep, hasLength(2));
  });

  testWidgets('edit a calculation loads it into the calculator', (
    tester,
  ) async {
    await history.addGeneration(
      GenerationEntry(
        id: 'g1',
        createdAt: DateTime(2026, 1, 9, 21, 0),
        mode: CalcMode.bedtime,
        time: DateTime(2026, 1, 10, 6, 30),
        tiredness: Tiredness.tired,
        cycleMinutes: 90,
      ),
    );
    await pumpApp(tester);
    await tap(tester, find.text('History'));
    expect(find.text('Wake up at 6:30 AM'), findsOneWidget);

    await tap(
      tester,
      find.descendant(
        of: find.byKey(const ValueKey('generation-g1')),
        matching: find.byTooltip('More options'),
      ),
    );
    await tap(tester, find.text('Edit'));

    // Back on the calculator, in bedtime mode with the loaded values.
    expect(find.byKey(const Key('wakeTimeCard')), findsOneWidget);
    expect(find.text('6:30 AM'), findsOneWidget);
    expect(find.text('~10 min to fall asleep'), findsOneWidget);
  });

  testWidgets('clear calculation history', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('calculateButton')));
    await back(tester);
    await tap(tester, find.text('History'));
    await tap(tester, find.byKey(const Key('historyMenu')));
    await tap(tester, find.text('Export CSV'));
    expect(exporter.exports.single.$1, 'calculation-history-2026-01-10.csv');

    await tap(tester, find.byKey(const Key('historyMenu')));
    await tap(tester, find.text('Clear history'));
    await tap(tester, find.byKey(const Key('confirmButton')));
    expect(history.generations, isEmpty);
    expect(find.text('No calculations yet'), findsOneWidget);
  });

  testWidgets('history screens fit a small phone in Portuguese', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('pt', 'BR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    for (var d = 1; d <= 30; d++) {
      await history.addSleep(sampleNight('n$d', d, 4 + d % 5));
    }
    await pumpApp(tester, size: const Size(1080, 2220), dpr: 3);

    await tester.dragUntilVisible(
      find.byKey(const Key('calculateButton')),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await tap(tester, find.byKey(const Key('calculateButton')));
    await tap(tester, find.byKey(const ValueKey('option-6')));
    await tap(tester, find.byKey(const Key('addToHistoryButton')));
    await back(tester);

    await tap(tester, find.text('Sono'));
    await tap(tester, find.text('30'));
    await tap(tester, find.byKey(const Key('sleepChart')));
    await tap(tester, find.text('Gerações'));
    await tap(tester, find.text('Sono'));
    await tap(tester, find.byKey(const Key('addNightButton')));
    expect(tester.takeException(), isNull);
  });
}
