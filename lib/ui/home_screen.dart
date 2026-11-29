import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatting.dart';
import '../data/history.dart';
import '../domain/calc_mode.dart';
import '../domain/sleep_calculator.dart';
import '../l10n/app_localizations.dart';
import 'about_screen.dart';
import 'calculator_form.dart';
import 'results_screen.dart';
import 'settings_screen.dart';
import 'widgets/time_card.dart';
import 'widgets/tiredness_selector.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.form});

  final CalculatorForm form;

  DateTime _todayAt(BuildContext context, TimeOfDay t) {
    final now = AppServices.of(context).clock();
    return DateTime(now.year, now.month, now.day, t.hour, t.minute);
  }

  Future<TimeOfDay?> _pick(BuildContext context, TimeOfDay initial) =>
      showTimePicker(context: context, initialTime: initial);

  /// Builds the calculation from the form, saves it to the calculation
  /// history and opens the results.
  void _calculate(BuildContext context) {
    final settings = SettingsScope.of(context).settings;
    final now = truncateToMinute(AppServices.of(context).clock());
    final tiredness = form.tiredness ?? settings.defaultTiredness;

    final DateTime time;
    DateTime? wakeBefore;
    switch (form.mode) {
      case CalcMode.wakeUp:
        final bed = form.bedtime;
        time = bed == null
            ? now
            : upcomingTime(hour: bed.hour, minute: bed.minute, reference: now);
        if (form.wakeBeforeEnabled) {
          wakeBefore = nextOccurrence(
            hour: form.wakeBefore.hour,
            minute: form.wakeBefore.minute,
            after: time,
          );
        }
      case CalcMode.bedtime:
        time = nextOccurrence(
          hour: form.wakeTime.hour,
          minute: form.wakeTime.minute,
          after: now,
        );
    }

    final entry = GenerationEntry(
      id: newHistoryId(),
      createdAt: now,
      mode: form.mode,
      time: time,
      tiredness: tiredness,
      cycleMinutes: settings.cycleMinutes,
      wakeBefore: wakeBefore,
    );
    HistoryScope.read(context).addGeneration(entry);
    openResults(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final defaultTiredness = SettingsScope.of(context)
        .settings
        .defaultTiredness;

    Widget sectionLabel(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.bedtime_rounded, color: scheme.primary),
            const SizedBox(width: 10),
            Flexible(
              child: Text(l10n.homeTitle, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.aboutTitle,
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: form,
          builder: (context, _) {
            final tiredness = form.tiredness ?? defaultTiredness;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    SegmentedButton<CalcMode>(
                      segments: [
                        ButtonSegment(
                          value: CalcMode.wakeUp,
                          icon: const Icon(Icons.wb_twilight_rounded),
                          label: Text(l10n.modeWakeUp),
                        ),
                        ButtonSegment(
                          value: CalcMode.bedtime,
                          icon: const Icon(Icons.nights_stay_rounded),
                          label: Text(l10n.modeBedtime),
                        ),
                      ],
                      selected: {form.mode},
                      onSelectionChanged: (s) => form.mode = s.first,
                    ),
                    const SizedBox(height: 24),
                    if (form.mode == CalcMode.wakeUp)
                      TimeCard(
                        key: const Key('bedtimeCard'),
                        label: l10n.bedtimeLabel,
                        icon: Icons.bed_rounded,
                        isNow: form.bedtime == null,
                        timeText: formatTime(
                          context,
                          form.bedtime == null
                              ? AppServices.of(context).clock()
                              : _todayAt(context, form.bedtime!),
                        ),
                        onTap: () async {
                          final picked = await _pick(
                            context,
                            form.bedtime ??
                                TimeOfDay.fromDateTime(
                                  AppServices.of(context).clock(),
                                ),
                          );
                          if (picked != null) form.bedtime = picked;
                        },
                        onNow: () => form.bedtime = null,
                      )
                    else
                      TimeCard(
                        key: const Key('wakeTimeCard'),
                        label: l10n.wakeTimeLabel,
                        icon: Icons.alarm_rounded,
                        timeText: formatTime(
                          context,
                          _todayAt(context, form.wakeTime),
                        ),
                        onTap: () async {
                          final picked = await _pick(context, form.wakeTime);
                          if (picked != null) form.wakeTime = picked;
                        },
                      ),
                    const SizedBox(height: 28),
                    sectionLabel(l10n.tirednessLabel),
                    TirednessSelector(
                      value: tiredness,
                      onChanged: (t) => form.tiredness = t,
                    ),
                    if (form.mode == CalcMode.wakeUp) ...[
                      const SizedBox(height: 20),
                      SwitchListTile(
                        key: const Key('wakeBeforeSwitch'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.wakeBeforeToggle),
                        secondary: const Icon(Icons.timer_outlined),
                        value: form.wakeBeforeEnabled,
                        onChanged: (v) => form.wakeBeforeEnabled = v,
                      ),
                      if (form.wakeBeforeEnabled) ...[
                        const SizedBox(height: 8),
                        TimeCard(
                          key: const Key('wakeBeforeCard'),
                          label: l10n.wakeBeforeLabel,
                          icon: Icons.alarm_rounded,
                          timeText: formatTime(
                            context,
                            _todayAt(context, form.wakeBefore),
                          ),
                          onTap: () async {
                            final picked = await _pick(
                              context,
                              form.wakeBefore,
                            );
                            if (picked != null) form.wakeBefore = picked;
                          },
                        ),
                      ],
                    ],
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      key: const Key('calculateButton'),
                      onPressed: () => _calculate(context),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(l10n.calculate),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
