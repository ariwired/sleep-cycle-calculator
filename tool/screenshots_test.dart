// Renders README screenshots with real fonts.
//
// Run: flutter test --update-goldens tool/screenshots_test.dart
// setMockInitialValues is test-only; this file runs under `flutter test`.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_cycle_calculator/app.dart';
import 'package:sleep_cycle_calculator/core/alarm.dart';
import 'package:sleep_cycle_calculator/data/settings.dart';

class _AndroidLikeAlarm implements AlarmLauncher {
  @override
  bool get isSupported => true;

  @override
  Future<bool> setAlarm(DateTime time, {required String message}) async => true;
}

/// Finds Flutter's bundled Roboto / Material Icons fonts from the test runner.
Directory _materialFonts() {
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.path != dir.parent.path) {
    final candidate = Directory('${dir.path}/material_fonts');
    if (candidate.existsSync()) return candidate;
    dir = dir.parent;
  }
  throw StateError('material_fonts not found');
}

Future<void> _loadFonts() async {
  final fonts = _materialFonts().path;
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$fonts/$name').readAsBytesSync());

  final roboto = FontLoader('Roboto');
  for (final f in [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]) {
    roboto.addFont(read(f));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('materialicons-regular.otf'));
  await icons.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.localesTestValue = [const Locale('pt', 'BR')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(
      SettingsRepository(await SharedPreferences.getInstance()),
    );
    await tester.pumpWidget(
      SleepCycleApp(
        settings: settings,
        alarmLauncher: _AndroidLikeAlarm(),
        clock: () => DateTime(2026, 1, 10, 22, 30),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> snap(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );

  testWidgets('home', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Cansado'));
    await tester.pumpAndSettle();
    await snap('1_home');
  });

  testWidgets('wake-up results', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('calculateButton')));
    await tester.pumpAndSettle();
    await snap('2_results');
  });

  testWidgets('wake-before window', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('wakeBeforeSwitch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calculateButton')));
    await tester.pumpAndSettle();
    await snap('3_window');
  });

  testWidgets('about', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Como funciona'));
    await tester.pumpAndSettle();
    await snap('4_about');
  });
}
