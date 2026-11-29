import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_cycle_calculator/app.dart';
import 'package:sleep_cycle_calculator/data/history.dart';
import 'package:sleep_cycle_calculator/data/settings.dart';

import 'fakes.dart';

void main() {
  late SettingsController settings;
  late HistoryController history;
  late FakeAlarmLauncher alarm;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsController(SettingsRepository(prefs));
    history = HistoryController(HistoryRepository(prefs));
    alarm = FakeAlarmLauncher();
  });

  Future<void> pumpApp(WidgetTester tester, {Locale? locale}) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (locale != null) {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    }
    await tester.pumpWidget(
      SleepCycleApp(
        settings: settings,
        history: history,
        alarmLauncher: alarm,
        exporter: FakeExporter(),
        clock: fixedNow,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> calculate(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('calculateButton')));
    await tester.pumpAndSettle();
  }

  testWidgets('home shows bedtime "now" and the tiredness options', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Sleep Cycle'), findsOneWidget);
    expect(find.text('Now · 10:00 PM'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('~15 min to fall asleep'), findsOneWidget);
  });

  testWidgets('wake-up mode lists 6 options with the longest first', (
    tester,
  ) async {
    await pumpApp(tester);
    await calculate(tester);

    expect(find.text('Wake up at'), findsOneWidget);
    for (var c = 1; c <= 6; c++) {
      expect(find.byKey(ValueKey('option-$c')), findsOneWidget);
    }
    expect(find.text('7:15 AM'), findsOneWidget);
    expect(find.text('5:45 AM'), findsOneWidget);
    expect(find.text('11:45 PM'), findsOneWidget);
    expect(find.textContaining('9h of sleep'), findsOneWidget);
    expect(find.text('Ideal'), findsNWidgets(3));
    expect(find.text('Below recommended'), findsNWidgets(2));
    expect(find.text('Too short'), findsNWidgets(4));
    expect(find.text('BEST OPTION'), findsNothing);

    final first = tester.getTopLeft(find.byKey(const ValueKey('option-6')));
    final last = tester.getTopLeft(find.byKey(const ValueKey('option-1')));
    expect(first.dy, lessThan(last.dy));
  });

  testWidgets('exhausted shows the sleep deprivation hint and shifts times', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Exhausted'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sleep deprivation'), findsOneWidget);
    expect(find.text('~5 min to fall asleep'), findsOneWidget);

    await calculate(tester);
    expect(find.text('7:05 AM'), findsOneWidget);
  });

  testWidgets('wake-before window filters and highlights the best option', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('wakeBeforeSwitch')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wakeBeforeCard')), findsOneWidget);

    await calculate(tester);
    expect(find.byKey(const ValueKey('option-6')), findsNothing);
    expect(find.byKey(const ValueKey('option-5')), findsOneWidget);
    expect(find.text('BEST OPTION'), findsOneWidget);
    expect(find.text('Only options before 7:00 AM.'), findsOneWidget);
  });

  testWidgets('bedtime mode drops bedtimes that already passed', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('When to sleep?'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wakeTimeCard')), findsOneWidget);
    expect(find.byKey(const Key('wakeBeforeSwitch')), findsNothing);

    await calculate(tester);
    expect(find.text('Go to bed at'), findsOneWidget);
    expect(find.byKey(const ValueKey('option-6')), findsNothing);
    expect(find.text('11:15 PM'), findsOneWidget);
    expect(find.byTooltip('Set alarm'), findsNothing);
  });

  testWidgets('alarm button sends the wake-up time', (tester) async {
    await pumpApp(tester);
    await calculate(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('option-5')),
        matching: find.byTooltip('Set alarm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(alarm.alarms, [DateTime(2026, 1, 11, 5, 45)]);
  });

  testWidgets('settings: 24 h format and cycle length apply to results', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24 h'));
    await tester.pumpAndSettle();
    expect(settings.settings.timeFormat, TimeFormatPreference.h24);

    await settings.update(settings.settings.copyWith(cycleMinutes: 100));
    await tester.pumpAndSettle();
    expect(find.text('100 min'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Now · 22:00'), findsOneWidget);

    await calculate(tester);
    expect(find.text('08:15'), findsOneWidget);
  });

  testWidgets('about screen lists the sources', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('How it works'));
    await tester.pumpAndSettle();
    expect(find.text('Limitations'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Physiology, Sleep Stages'), 200);
    expect(find.text('Physiology, Sleep Stages'), findsOneWidget);
  });

  testWidgets('fits a small phone screen without overflow', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('pt', 'BR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SleepCycleApp(
        settings: settings,
        history: history,
        alarmLauncher: alarm,
        exporter: FakeExporter(),
        clock: fixedNow,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Exausto'));
    await tester.pumpAndSettle();
    final homeList = find.byType(ListView).first;
    await tester.dragUntilVisible(
      find.byKey(const Key('wakeBeforeSwitch')),
      homeList,
      const Offset(0, -200),
    );
    await tester.tap(find.byKey(const Key('wakeBeforeSwitch')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.byKey(const Key('calculateButton')),
      homeList,
      const Offset(0, -200),
    );
    await calculate(tester);
    expect(find.text('Acorde às'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Como funciona'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('is translated to Portuguese', (tester) async {
    await pumpApp(tester, locale: const Locale('pt', 'BR'));
    expect(find.text('Calcular'), findsNWidgets(2));
    expect(find.text('Quando acordar?'), findsOneWidget);
    await calculate(tester);
    expect(find.text('Acorde às'), findsOneWidget);
    expect(find.textContaining('6 ciclos'), findsOneWidget);
    expect(find.text('+1 dia'), findsWidgets);
  });

  testWidgets('language can be switched in settings and is saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SleepCycleApp(
        settings: settings,
        history: history,
        alarmLauncher: alarm,
        exporter: FakeExporter(),
        clock: fixedNow,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Calculate'), findsWidgets);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text('Configurações'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    expect(settings.settings.language, LanguagePreference.ptBr);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Calcular'), findsWidgets);
    expect(find.text('Quando acordar?'), findsOneWidget);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('languageSelector')),
        matching: find.text('System'),
      ),
    );
    await tester.pumpAndSettle();
    expect(settings.settings.language, LanguagePreference.system);
    expect(tester.takeException(), isNull);
  });
}
