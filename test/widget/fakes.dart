import 'package:sleep_cycle_calculator/core/alarm.dart';
import 'package:sleep_cycle_calculator/core/exporter.dart';

class FakeAlarmLauncher implements AlarmLauncher {
  final List<DateTime> alarms = [];

  @override
  bool get isSupported => true;

  @override
  Future<bool> setAlarm(DateTime time, {required String message}) async {
    alarms.add(time);
    return true;
  }
}

class FakeExporter implements FileExporter {
  final List<(String, String)> exports = [];

  @override
  Future<bool> exportCsv({
    required String fileName,
    required String content,
  }) async {
    exports.add((fileName, content));
    return true;
  }
}

/// Fixed "now": 10 Jan 2026, 22:00.
DateTime fixedNow() => DateTime(2026, 1, 10, 22, 0);
