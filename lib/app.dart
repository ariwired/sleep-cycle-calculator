import 'package:flutter/material.dart';

import 'core/alarm.dart';
import 'core/theme.dart';
import 'data/settings.dart';
import 'l10n/app_localizations.dart';
import 'ui/home_screen.dart';

/// Gives the widget tree access to the [SettingsController] and rebuilds
/// dependents when settings change.
class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    super.key,
    required SettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static SettingsController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

class SleepCycleApp extends StatelessWidget {
  const SleepCycleApp({
    super.key,
    required this.settings,
    this.alarmLauncher = const SystemAlarmLauncher(),
    this.clock = DateTime.now,
  });

  final SettingsController settings;
  final AlarmLauncher alarmLauncher;

  /// Injected so tests can freeze time.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final use24h = settings.settings.alwaysUse24HourFormat;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: buildDarkTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: ThemeMode.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              if (use24h == null) return child!;
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: use24h),
                child: child!,
              );
            },
            home: HomeScreen(alarmLauncher: alarmLauncher, clock: clock),
          );
        },
      ),
    );
  }
}
