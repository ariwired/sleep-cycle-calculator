import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';

/// Opens the system clock app with an alarm pre-filled.
///
/// Only Android exposes a public intent for this (`AlarmClock.ACTION_SET_ALARM`);
/// iOS does not allow third-party apps to create alarms.
abstract class AlarmLauncher {
  bool get isSupported;

  /// Returns `true` if the clock app was opened.
  Future<bool> setAlarm(DateTime time, {required String message});
}

class SystemAlarmLauncher implements AlarmLauncher {
  const SystemAlarmLauncher();

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> setAlarm(DateTime time, {required String message}) async {
    if (!isSupported) return false;
    final intent = AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.HOUR': time.hour,
        'android.intent.extra.alarm.MINUTES': time.minute,
        'android.intent.extra.alarm.MESSAGE': message,
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    );
    try {
      await intent.launch();
      return true;
    } catch (_) {
      return false;
    }
  }
}
