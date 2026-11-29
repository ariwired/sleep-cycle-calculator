import 'package:flutter/material.dart';

import '../app.dart';
import '../data/settings.dart';
import '../domain/sleep_calculator.dart';
import '../l10n/app_localizations.dart';
import 'widgets/tiredness_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = SettingsScope.of(context);
    final settings = controller.settings;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget section(String title, Widget child, {String? help}) => Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (help != null) ...[
            const SizedBox(height: 4),
            Text(
              help,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );

    const steps =
        (SleepCalculator.maxCycleMinutes - SleepCalculator.minCycleMinutes) ~/
        5;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                section(
                  l10n.settingsLanguage,
                  SegmentedButton<LanguagePreference>(
                    key: const Key('languageSelector'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: LanguagePreference.system,
                        label: Text(l10n.languageSystem),
                      ),
                      const ButtonSegment(
                        value: LanguagePreference.ptBr,
                        label: Text('Português'),
                      ),
                      const ButtonSegment(
                        value: LanguagePreference.en,
                        label: Text('English'),
                      ),
                    ],
                    selected: {settings.language},
                    onSelectionChanged: (s) =>
                        controller.update(settings.copyWith(language: s.first)),
                  ),
                ),
                section(
                  l10n.settingsCycleLength,
                  help: l10n.settingsCycleLengthHelp,
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          key: const Key('cycleSlider'),
                          min: SleepCalculator.minCycleMinutes.toDouble(),
                          max: SleepCalculator.maxCycleMinutes.toDouble(),
                          divisions: steps,
                          value: settings.cycleMinutes.toDouble(),
                          label: l10n.minutesValue(settings.cycleMinutes),
                          onChanged: (v) => controller.update(
                            settings.copyWith(cycleMinutes: v.round()),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text(
                          l10n.minutesValue(settings.cycleMinutes),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                section(
                  l10n.settingsDefaultTiredness,
                  TirednessSelector(
                    value: settings.defaultTiredness,
                    showDetails: false,
                    onChanged: (t) => controller.update(
                      settings.copyWith(defaultTiredness: t),
                    ),
                  ),
                ),
                section(
                  l10n.settingsTimeFormat,
                  SegmentedButton<TimeFormatPreference>(
                    segments: [
                      ButtonSegment(
                        value: TimeFormatPreference.system,
                        label: Text(l10n.timeFormatSystem),
                      ),
                      ButtonSegment(
                        value: TimeFormatPreference.h24,
                        label: Text(l10n.timeFormat24),
                      ),
                      ButtonSegment(
                        value: TimeFormatPreference.h12,
                        label: Text(l10n.timeFormat12),
                      ),
                    ],
                    selected: {settings.timeFormat},
                    onSelectionChanged: (s) => controller.update(
                      settings.copyWith(timeFormat: s.first),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: settings == const AppSettings()
                      ? null
                      : controller.reset,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: Text(l10n.settingsReset),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
