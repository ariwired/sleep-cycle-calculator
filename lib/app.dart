import 'package:flutter/material.dart';

import 'core/alarm.dart';
import 'core/exporter.dart';
import 'core/theme.dart';
import 'data/history.dart';
import 'data/settings.dart';
import 'l10n/app_localizations.dart';
import 'ui/shell.dart';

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

/// Gives the widget tree access to the sleep log and calculation history.
class HistoryScope extends InheritedNotifier<HistoryController> {
  const HistoryScope({
    super.key,
    required HistoryController controller,
    required super.child,
  }) : super(notifier: controller);

  static HistoryController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HistoryScope>()!.notifier!;

  /// Access without subscribing to changes (for callbacks).
  static HistoryController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HistoryScope>()!.notifier!;
}

/// Platform services and the clock, injectable so tests can fake them.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.alarmLauncher,
    required this.exporter,
    required this.clock,
    required super.child,
  });

  final AlarmLauncher alarmLauncher;
  final FileExporter exporter;
  final DateTime Function() clock;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()!;

  @override
  bool updateShouldNotify(AppServices old) =>
      alarmLauncher != old.alarmLauncher ||
      exporter != old.exporter ||
      clock != old.clock;
}

class SleepCycleApp extends StatelessWidget {
  const SleepCycleApp({
    super.key,
    required this.settings,
    required this.history,
    this.alarmLauncher = const SystemAlarmLauncher(),
    this.exporter = const ShareFileExporter(),
    this.clock = DateTime.now,
  });

  final SettingsController settings;
  final HistoryController history;
  final AlarmLauncher alarmLauncher;
  final FileExporter exporter;

  /// Injected so tests can freeze time.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      alarmLauncher: alarmLauncher,
      exporter: exporter,
      clock: clock,
      child: HistoryScope(
        controller: history,
        child: SettingsScope(
          controller: settings,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) {
              final use24h = settings.settings.alwaysUse24HourFormat;
              return MaterialApp(
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context).appTitle,
                debugShowCheckedModeBanner: false,
                theme: buildDarkTheme(),
                darkTheme: buildDarkTheme(),
                themeMode: ThemeMode.dark,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: settings.settings.language.locale,
                builder: (context, child) {
                  if (use24h == null) return child!;
                  return MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(alwaysUse24HourFormat: use24h),
                    child: child!,
                  );
                },
                home: const HomeShell(),
              );
            },
          ),
        ),
      ),
    );
  }
}
