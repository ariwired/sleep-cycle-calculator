import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_cycle_calculator/data/settings.dart';
import 'package:sleep_cycle_calculator/domain/tiredness.dart';

void main() {
  Future<SettingsRepository> repo([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return SettingsRepository(await SharedPreferences.getInstance());
  }

  test('loads defaults when nothing is stored', () async {
    expect((await repo()).load(), const AppSettings());
  });

  test('round-trips saved settings', () async {
    final r = await repo();
    const s = AppSettings(
      cycleMinutes: 100,
      defaultTiredness: Tiredness.tired,
      timeFormat: TimeFormatPreference.h24,
      language: LanguagePreference.ptBr,
    );
    await r.save(s);
    expect(r.load(), s);
  });

  test('ignores invalid stored values', () async {
    final r = await repo({
      'cycle_minutes': 300,
      'default_tiredness': 'sleepwalking',
      'time_format': 'sundial',
      'language': 'klingon',
    });
    expect(r.load(), const AppSettings());
  });

  test('controller notifies and persists on update', () async {
    final r = await repo();
    final controller = SettingsController(r);
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.update(controller.settings.copyWith(cycleMinutes: 85));
    expect(notified, 1);
    expect(r.load().cycleMinutes, 85);

    await controller.update(controller.settings);
    expect(notified, 1);

    await controller.reset();
    expect(controller.settings, const AppSettings());
    expect(notified, 2);
  });

  test('alwaysUse24HourFormat maps the preference', () {
    expect(const AppSettings().alwaysUse24HourFormat, isNull);
    expect(
      const AppSettings(timeFormat: TimeFormatPreference.h24)
          .alwaysUse24HourFormat,
      isTrue,
    );
    expect(
      const AppSettings(timeFormat: TimeFormatPreference.h12)
          .alwaysUse24HourFormat,
      isFalse,
    );
  });
}
