import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Cycle Calculator'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep Cycles'**
  String get homeTitle;

  /// No description provided for @modeWakeUp.
  ///
  /// In en, this message translates to:
  /// **'When to wake up?'**
  String get modeWakeUp;

  /// No description provided for @modeBedtime.
  ///
  /// In en, this message translates to:
  /// **'When to sleep?'**
  String get modeBedtime;

  /// No description provided for @bedtimeLabel.
  ///
  /// In en, this message translates to:
  /// **'I\'m going to bed at'**
  String get bedtimeLabel;

  /// No description provided for @wakeTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'I need to wake up at'**
  String get wakeTimeLabel;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @tirednessLabel.
  ///
  /// In en, this message translates to:
  /// **'How tired are you?'**
  String get tirednessLabel;

  /// No description provided for @tirednessExhausted.
  ///
  /// In en, this message translates to:
  /// **'Exhausted'**
  String get tirednessExhausted;

  /// No description provided for @tirednessTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get tirednessTired;

  /// No description provided for @tirednessNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get tirednessNormal;

  /// No description provided for @tirednessNotSleepy.
  ///
  /// In en, this message translates to:
  /// **'Not sleepy'**
  String get tirednessNotSleepy;

  /// No description provided for @fallAsleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min to fall asleep'**
  String fallAsleepMinutes(int minutes);

  /// No description provided for @exhaustedHint.
  ///
  /// In en, this message translates to:
  /// **'Falling asleep in under 8 minutes is a common sign of sleep deprivation. Try to prioritize a full night tonight.'**
  String get exhaustedHint;

  /// No description provided for @wakeBeforeToggle.
  ///
  /// In en, this message translates to:
  /// **'Wake me up before…'**
  String get wakeBeforeToggle;

  /// No description provided for @wakeBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest wake-up time'**
  String get wakeBeforeLabel;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @resultsWakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Wake up at'**
  String get resultsWakeTitle;

  /// No description provided for @resultsBedTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to bed at'**
  String get resultsBedTitle;

  /// No description provided for @resultsWakeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Going to bed at {time} and falling asleep around {asleep}.'**
  String resultsWakeSubtitle(String time, String asleep);

  /// No description provided for @resultsBedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To wake up at {time}. Times already include ~{minutes} min to fall asleep.'**
  String resultsBedSubtitle(String time, int minutes);

  /// No description provided for @resultsWindow.
  ///
  /// In en, this message translates to:
  /// **'Only options before {time}.'**
  String resultsWindow(String time);

  /// No description provided for @cycles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cycle} other{{count} cycles}}'**
  String cycles(int count);

  /// No description provided for @hoursOfSleep.
  ///
  /// In en, this message translates to:
  /// **'{duration} of sleep'**
  String hoursOfSleep(String duration);

  /// No description provided for @qualityIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get qualityIdeal;

  /// No description provided for @qualityAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Below recommended'**
  String get qualityAcceptable;

  /// No description provided for @qualityPoor.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get qualityPoor;

  /// No description provided for @bestOption.
  ///
  /// In en, this message translates to:
  /// **'Best option'**
  String get bestOption;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'+1 day'**
  String get nextDay;

  /// No description provided for @noOptionsWindow.
  ///
  /// In en, this message translates to:
  /// **'No full sleep cycle fits before {time}.'**
  String noOptionsWindow(String time);

  /// No description provided for @noOptionsBedtime.
  ///
  /// In en, this message translates to:
  /// **'All bedtimes for this wake-up time have already passed.'**
  String get noOptionsBedtime;

  /// No description provided for @noOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a later time or adjust how tired you feel.'**
  String get noOptionsHint;

  /// No description provided for @setAlarm.
  ///
  /// In en, this message translates to:
  /// **'Set alarm'**
  String get setAlarm;

  /// No description provided for @alarmMessage.
  ///
  /// In en, this message translates to:
  /// **'Wake up — end of sleep cycle'**
  String get alarmMessage;

  /// No description provided for @alarmError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the clock app.'**
  String get alarmError;

  /// No description provided for @legendTitle.
  ///
  /// In en, this message translates to:
  /// **'Based on ≥ 7 h of sleep recommended for adults (AASM).'**
  String get legendTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsCycleLength.
  ///
  /// In en, this message translates to:
  /// **'Sleep cycle length'**
  String get settingsCycleLength;

  /// No description provided for @settingsCycleLengthHelp.
  ///
  /// In en, this message translates to:
  /// **'The average is 90 minutes, but cycles vary from person to person (about 80–120 min).'**
  String get settingsCycleLengthHelp;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @settingsDefaultTiredness.
  ///
  /// In en, this message translates to:
  /// **'Default tiredness'**
  String get settingsDefaultTiredness;

  /// No description provided for @settingsTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get settingsTimeFormat;

  /// No description provided for @timeFormatSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get timeFormatSystem;

  /// No description provided for @timeFormat24.
  ///
  /// In en, this message translates to:
  /// **'24 h'**
  String get timeFormat24;

  /// No description provided for @timeFormat12.
  ///
  /// In en, this message translates to:
  /// **'12 h'**
  String get timeFormat12;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get settingsReset;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get aboutTitle;

  /// No description provided for @aboutHowTitle.
  ///
  /// In en, this message translates to:
  /// **'The math'**
  String get aboutHowTitle;

  /// No description provided for @aboutHowBody.
  ///
  /// In en, this message translates to:
  /// **'During the night your brain cycles through light sleep (N1, N2), deep sleep (N3) and REM sleep. One full cycle lasts about 90 minutes on average, and a typical night has 4 to 6 cycles.\n\nWaking up abruptly from deep sleep causes more grogginess (sleep inertia) than waking up from light sleep. At the end of a cycle sleep is lighter, so the app suggests times that line up with the end of full cycles.\n\nThe app adds the estimated time to fall asleep (5–30 min, based on how tired you are) and then adds full cycles.'**
  String get aboutHowBody;

  /// No description provided for @aboutColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the colors mean'**
  String get aboutColorsTitle;

  /// No description provided for @aboutColorsIdeal.
  ///
  /// In en, this message translates to:
  /// **'7 hours or more — meets the recommendation for adults.'**
  String get aboutColorsIdeal;

  /// No description provided for @aboutColorsAcceptable.
  ///
  /// In en, this message translates to:
  /// **'6 to 7 hours — fine occasionally, but not as a habit.'**
  String get aboutColorsAcceptable;

  /// No description provided for @aboutColorsPoor.
  ///
  /// In en, this message translates to:
  /// **'Less than 6 hours — regularly sleeping this little is linked to health risks.'**
  String get aboutColorsPoor;

  /// No description provided for @aboutLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Limitations'**
  String get aboutLimitsTitle;

  /// No description provided for @aboutLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'90 minutes is an average: the first cycle is often shorter (70–100 min) and later ones longer (90–120 min). Sleep need also varies with age, genetics and health. This app is an educational estimate, not a medical device. If you have persistent trouble sleeping, talk to a healthcare professional.'**
  String get aboutLimitsBody;

  /// No description provided for @aboutSourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get aboutSourcesTitle;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopied;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · MIT License'**
  String aboutVersion(String version);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
