import 'package:flutter/material.dart';

import '../app.dart';
import '../core/alarm.dart';
import '../core/formatting.dart';
import '../domain/sleep_calculator.dart';
import '../domain/tiredness.dart';
import '../l10n/app_localizations.dart';
import 'about_screen.dart';
import 'results_screen.dart';
import 'settings_screen.dart';
import 'widgets/time_card.dart';
import 'widgets/tiredness_selector.dart';

enum CalcMode { wakeUp, bedtime }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.alarmLauncher,
    required this.clock,
  });

  final AlarmLauncher alarmLauncher;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CalcMode _mode = CalcMode.wakeUp;

  /// `null` means "now".
  TimeOfDay? _bedtime;
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  bool _wakeBeforeEnabled = false;
  TimeOfDay _wakeBefore = const TimeOfDay(hour: 7, minute: 0);
  Tiredness? _tiredness;

  Tiredness get _effectiveTiredness =>
      _tiredness ?? SettingsScope.of(context).settings.defaultTiredness;

  DateTime _todayAt(TimeOfDay t) {
    final now = widget.clock();
    return DateTime(now.year, now.month, now.day, t.hour, t.minute);
  }

  Future<TimeOfDay?> _pick(TimeOfDay initial) =>
      showTimePicker(context: context, initialTime: initial);

  Future<void> _pickBedtime() async {
    final initial = _bedtime ?? TimeOfDay.fromDateTime(widget.clock());
    final picked = await _pick(initial);
    if (picked != null) setState(() => _bedtime = picked);
  }

  Future<void> _pickWakeTime() async {
    final picked = await _pick(_wakeTime);
    if (picked != null) setState(() => _wakeTime = picked);
  }

  Future<void> _pickWakeBefore() async {
    final picked = await _pick(_wakeBefore);
    if (picked != null) setState(() => _wakeBefore = picked);
  }

  void _calculate() {
    final calculator = SettingsScope.of(context).settings.calculator;
    final now = truncateToMinute(widget.clock());
    final tiredness = _effectiveTiredness;

    final ResultsData data;
    switch (_mode) {
      case CalcMode.wakeUp:
        final bedtime = _bedtime == null
            ? now
            : upcomingTime(
                hour: _bedtime!.hour,
                minute: _bedtime!.minute,
                reference: now,
              );
        final wakeBefore = _wakeBeforeEnabled
            ? nextOccurrence(
                hour: _wakeBefore.hour,
                minute: _wakeBefore.minute,
                after: bedtime,
              )
            : null;
        data = ResultsData.wakeUp(
          options: calculator.wakeTimesFor(
            bedtime: bedtime,
            tiredness: tiredness,
            wakeBefore: wakeBefore,
          ),
          bedtime: bedtime,
          fallAsleepAt: bedtime.add(tiredness.fallAsleepDelay),
          wakeBefore: wakeBefore,
        );
      case CalcMode.bedtime:
        final wakeTime = nextOccurrence(
          hour: _wakeTime.hour,
          minute: _wakeTime.minute,
          after: now,
        );
        data = ResultsData.bedtime(
          options: calculator.bedtimesFor(
            wakeTime: wakeTime,
            tiredness: tiredness,
            notBefore: now,
          ),
          wakeTime: wakeTime,
          tiredness: tiredness,
        );
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(
          data: data,
          today: now,
          alarmLauncher: widget.alarmLauncher,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
        child: Center(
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
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: 24),
                if (_mode == CalcMode.wakeUp) ...[
                  TimeCard(
                    key: const Key('bedtimeCard'),
                    label: l10n.bedtimeLabel,
                    icon: Icons.bed_rounded,
                    isNow: _bedtime == null,
                    timeText: formatTime(
                      context,
                      _bedtime == null ? widget.clock() : _todayAt(_bedtime!),
                    ),
                    onTap: _pickBedtime,
                    onNow: () => setState(() => _bedtime = null),
                  ),
                ] else
                  TimeCard(
                    key: const Key('wakeTimeCard'),
                    label: l10n.wakeTimeLabel,
                    icon: Icons.alarm_rounded,
                    timeText: formatTime(context, _todayAt(_wakeTime)),
                    onTap: _pickWakeTime,
                  ),
                const SizedBox(height: 28),
                sectionLabel(l10n.tirednessLabel),
                TirednessSelector(
                  value: _effectiveTiredness,
                  onChanged: (t) => setState(() => _tiredness = t),
                ),
                if (_mode == CalcMode.wakeUp) ...[
                  const SizedBox(height: 20),
                  SwitchListTile(
                    key: const Key('wakeBeforeSwitch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.wakeBeforeToggle),
                    secondary: const Icon(Icons.timer_outlined),
                    value: _wakeBeforeEnabled,
                    onChanged: (v) => setState(() => _wakeBeforeEnabled = v),
                  ),
                  if (_wakeBeforeEnabled) ...[
                    const SizedBox(height: 8),
                    TimeCard(
                      key: const Key('wakeBeforeCard'),
                      label: l10n.wakeBeforeLabel,
                      icon: Icons.alarm_rounded,
                      timeText: formatTime(context, _todayAt(_wakeBefore)),
                      onTap: _pickWakeBefore,
                    ),
                  ],
                ],
                const SizedBox(height: 32),
                FilledButton.icon(
                  key: const Key('calculateButton'),
                  onPressed: _calculate,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(l10n.calculate),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
