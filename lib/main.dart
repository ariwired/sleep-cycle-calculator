import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/history.dart';
import 'data/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    SleepCycleApp(
      settings: SettingsController(SettingsRepository(prefs)),
      history: HistoryController(HistoryRepository(prefs)),
    ),
  );
}
