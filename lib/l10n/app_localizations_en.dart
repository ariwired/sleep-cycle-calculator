// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sleep Cycle Calculator';

  @override
  String get homeTitle => 'Sleep Cycles';

  @override
  String get modeWakeUp => 'When to wake up?';

  @override
  String get modeBedtime => 'When to sleep?';

  @override
  String get bedtimeLabel => 'I\'m going to bed at';

  @override
  String get wakeTimeLabel => 'I need to wake up at';

  @override
  String get now => 'Now';

  @override
  String get change => 'Change';

  @override
  String get tirednessLabel => 'How tired are you?';

  @override
  String get tirednessExhausted => 'Exhausted';

  @override
  String get tirednessTired => 'Tired';

  @override
  String get tirednessNormal => 'Normal';

  @override
  String get tirednessNotSleepy => 'Not sleepy';

  @override
  String fallAsleepMinutes(int minutes) {
    return '~$minutes min to fall asleep';
  }

  @override
  String get exhaustedHint =>
      'Falling asleep in under 8 minutes is a common sign of sleep deprivation. Try to prioritize a full night tonight.';

  @override
  String get wakeBeforeToggle => 'Wake me up before…';

  @override
  String get wakeBeforeLabel => 'Latest wake-up time';

  @override
  String get calculate => 'Calculate';

  @override
  String get resultsWakeTitle => 'Wake up at';

  @override
  String get resultsBedTitle => 'Go to bed at';

  @override
  String resultsWakeSubtitle(String time, String asleep) {
    return 'Going to bed at $time and falling asleep around $asleep.';
  }

  @override
  String resultsBedSubtitle(String time, int minutes) {
    return 'To wake up at $time. Times already include ~$minutes min to fall asleep.';
  }

  @override
  String resultsWindow(String time) {
    return 'Only options before $time.';
  }

  @override
  String cycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles',
      one: '1 cycle',
    );
    return '$_temp0';
  }

  @override
  String hoursOfSleep(String duration) {
    return '$duration of sleep';
  }

  @override
  String get qualityIdeal => 'Ideal';

  @override
  String get qualityAcceptable => 'Below recommended';

  @override
  String get qualityPoor => 'Too short';

  @override
  String get bestOption => 'Best option';

  @override
  String get nextDay => '+1 day';

  @override
  String noOptionsWindow(String time) {
    return 'No full sleep cycle fits before $time.';
  }

  @override
  String get noOptionsBedtime =>
      'All bedtimes for this wake-up time have already passed.';

  @override
  String get noOptionsHint => 'Try a later time or adjust how tired you feel.';

  @override
  String get setAlarm => 'Set alarm';

  @override
  String get alarmMessage => 'Wake up — end of sleep cycle';

  @override
  String get alarmError => 'Couldn\'t open the clock app.';

  @override
  String get legendTitle =>
      'Based on ≥ 7 h of sleep recommended for adults (AASM).';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsCycleLength => 'Sleep cycle length';

  @override
  String get settingsCycleLengthHelp =>
      'The average is 90 minutes, but cycles vary from person to person (about 80–120 min).';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get settingsDefaultTiredness => 'Default tiredness';

  @override
  String get settingsTimeFormat => 'Time format';

  @override
  String get timeFormatSystem => 'System';

  @override
  String get timeFormat24 => '24 h';

  @override
  String get timeFormat12 => '12 h';

  @override
  String get settingsReset => 'Restore defaults';

  @override
  String get aboutTitle => 'How it works';

  @override
  String get aboutHowTitle => 'The math';

  @override
  String get aboutHowBody =>
      'During the night your brain cycles through light sleep (N1, N2), deep sleep (N3) and REM sleep. One full cycle lasts about 90 minutes on average, and a typical night has 4 to 6 cycles.\n\nWaking up abruptly from deep sleep causes more grogginess (sleep inertia) than waking up from light sleep. At the end of a cycle sleep is lighter, so the app suggests times that line up with the end of full cycles.\n\nThe app adds the estimated time to fall asleep (5–30 min, based on how tired you are) and then adds full cycles.';

  @override
  String get aboutColorsTitle => 'What the colors mean';

  @override
  String get aboutColorsIdeal =>
      '7 hours or more — meets the recommendation for adults.';

  @override
  String get aboutColorsAcceptable =>
      '6 to 7 hours — fine occasionally, but not as a habit.';

  @override
  String get aboutColorsPoor =>
      'Less than 6 hours — regularly sleeping this little is linked to health risks.';

  @override
  String get aboutLimitsTitle => 'Limitations';

  @override
  String get aboutLimitsBody =>
      '90 minutes is an average: the first cycle is often shorter (70–100 min) and later ones longer (90–120 min). Sleep need also varies with age, genetics and health. This app is an educational estimate, not a medical device. If you have persistent trouble sleeping, talk to a healthcare professional.';

  @override
  String get aboutSourcesTitle => 'Sources';

  @override
  String get linkCopied => 'Link copied to clipboard';

  @override
  String aboutVersion(String version) {
    return 'Version $version · MIT License';
  }
}
