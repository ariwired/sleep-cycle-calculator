import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sleep_calculator.dart';
import '../domain/tiredness.dart';

/// How times are displayed: follow the device, or force 24 h / 12 h.
enum TimeFormatPreference { system, h24, h12 }

/// App language: follow the device, or force Portuguese (Brazil) / English.
enum LanguagePreference {
  system(null),
  ptBr(Locale('pt', 'BR')),
  en(Locale('en'));

  const LanguagePreference(this.locale);

  /// `null` means "use the device language".
  final Locale? locale;
}

@immutable
class AppSettings {
  const AppSettings({
    this.cycleMinutes = 90,
    this.defaultTiredness = Tiredness.normal,
    this.timeFormat = TimeFormatPreference.system,
    this.language = LanguagePreference.system,
  });

  final int cycleMinutes;
  final Tiredness defaultTiredness;
  final TimeFormatPreference timeFormat;
  final LanguagePreference language;

  SleepCalculator get calculator =>
      SleepCalculator(cycleLength: Duration(minutes: cycleMinutes));

  /// `null` means "use the device setting".
  bool? get alwaysUse24HourFormat => switch (timeFormat) {
    TimeFormatPreference.system => null,
    TimeFormatPreference.h24 => true,
    TimeFormatPreference.h12 => false,
  };

  AppSettings copyWith({
    int? cycleMinutes,
    Tiredness? defaultTiredness,
    TimeFormatPreference? timeFormat,
    LanguagePreference? language,
  }) => AppSettings(
    cycleMinutes: cycleMinutes ?? this.cycleMinutes,
    defaultTiredness: defaultTiredness ?? this.defaultTiredness,
    timeFormat: timeFormat ?? this.timeFormat,
    language: language ?? this.language,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.cycleMinutes == cycleMinutes &&
      other.defaultTiredness == defaultTiredness &&
      other.timeFormat == timeFormat &&
      other.language == language;

  @override
  int get hashCode =>
      Object.hash(cycleMinutes, defaultTiredness, timeFormat, language);
}

/// Reads and writes [AppSettings] to the device's key-value storage.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kCycle = 'cycle_minutes';
  static const _kTiredness = 'default_tiredness';
  static const _kTimeFormat = 'time_format';
  static const _kLanguage = 'language';

  AppSettings load() {
    const defaults = AppSettings();
    final cycle = _prefs.getInt(_kCycle);
    final format = _prefs.getString(_kTimeFormat);
    final language = _prefs.getString(_kLanguage);
    return AppSettings(
      cycleMinutes:
          cycle != null &&
              cycle >= SleepCalculator.minCycleMinutes &&
              cycle <= SleepCalculator.maxCycleMinutes
          ? cycle
          : defaults.cycleMinutes,
      defaultTiredness: Tiredness.fromName(_prefs.getString(_kTiredness)),
      timeFormat: TimeFormatPreference.values.firstWhere(
        (f) => f.name == format,
        orElse: () => defaults.timeFormat,
      ),
      language: LanguagePreference.values.firstWhere(
        (l) => l.name == language,
        orElse: () => defaults.language,
      ),
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setInt(_kCycle, settings.cycleMinutes);
    await _prefs.setString(_kTiredness, settings.defaultTiredness.name);
    await _prefs.setString(_kTimeFormat, settings.timeFormat.name);
    await _prefs.setString(_kLanguage, settings.language.name);
  }
}

/// Holds the current settings and notifies listeners when they change.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository) : _settings = _repository.load();

  final SettingsRepository _repository;
  AppSettings _settings;

  AppSettings get settings => _settings;

  Future<void> update(AppSettings settings) async {
    if (settings == _settings) return;
    _settings = settings;
    notifyListeners();
    await _repository.save(settings);
  }

  Future<void> reset() => update(const AppSettings());
}
