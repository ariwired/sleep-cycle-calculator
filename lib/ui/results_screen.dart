import 'package:flutter/material.dart';

import '../core/alarm.dart';
import '../core/formatting.dart';
import '../core/theme.dart';
import '../domain/sleep_calculator.dart';
import '../domain/sleep_quality.dart';
import '../domain/tiredness.dart';
import '../l10n/app_localizations.dart';
import 'widgets/sleep_option_card.dart';

/// What the results screen needs to render, for either calculation mode.
class ResultsData {
  ResultsData.wakeUp({
    required List<SleepOption> options,
    required DateTime this.bedtime,
    required DateTime this.fallAsleepAt,
    this.wakeBefore,
  }) : isWakeUpMode = true,
       wakeTime = null,
       tiredness = null,
       // Most sleep first, so the best options are on top.
       options = options.reversed.toList();

  ResultsData.bedtime({
    required this.options,
    required DateTime this.wakeTime,
    required Tiredness this.tiredness,
  }) : isWakeUpMode = false,
       bedtime = null,
       fallAsleepAt = null,
       wakeBefore = null;

  final bool isWakeUpMode;
  final List<SleepOption> options;
  final DateTime? bedtime;
  final DateTime? fallAsleepAt;
  final DateTime? wakeBefore;
  final DateTime? wakeTime;
  final Tiredness? tiredness;

  /// Only highlight a "best option" when the list was constrained.
  bool get highlightBest => wakeBefore != null;
}

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.data,
    required this.today,
    required this.alarmLauncher,
  });

  final ResultsData data;

  /// Used to decide whether a time falls on the next day.
  final DateTime today;
  final AlarmLauncher alarmLauncher;

  Future<void> _setAlarm(BuildContext context, DateTime time) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await alarmLauncher.setAlarm(time, message: l10n.alarmMessage);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.alarmError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final best = data.highlightBest ? SleepCalculator.best(data.options) : null;

    final String subtitle;
    if (data.isWakeUpMode) {
      subtitle = l10n.resultsWakeSubtitle(
        formatTime(context, data.bedtime!),
        formatTime(context, data.fallAsleepAt!),
      );
    } else {
      subtitle = l10n.resultsBedSubtitle(
        formatTime(context, data.wakeTime!),
        data.tiredness!.fallAsleepMinutes,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          data.isWakeUpMode ? l10n.resultsWakeTitle : l10n.resultsBedTitle,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Text(
                  subtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (data.wakeBefore != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.resultsWindow(formatTime(context, data.wakeBefore!)),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (data.options.isEmpty)
                  _EmptyState(
                    message: data.isWakeUpMode
                        ? l10n.noOptionsWindow(
                            formatTime(context, data.wakeBefore!),
                          )
                        : l10n.noOptionsBedtime,
                  )
                else ...[
                  for (final option in data.options) ...[
                    _buildCard(context, option, option == best),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  const _Legend(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, SleepOption option, bool isBest) {
    final time = data.isWakeUpMode ? option.wakeTime : option.bedtime;
    return SleepOptionCard(
      key: ValueKey('option-${option.cycles}'),
      option: option,
      time: time,
      isBest: isBest,
      showNextDay: !isSameDay(time, today),
      onSetAlarm: data.isWakeUpMode && alarmLauncher.isSupported
          ? () => _setAlarm(context, option.wakeTime)
          : null,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.hourglass_empty_rounded,
              size: 48,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noOptionsHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final q in SleepQuality.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(q.icon, size: 16, color: q.color),
                  const SizedBox(width: 4),
                  Text(q.label(l10n), style: style),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.legendTitle, style: style),
      ],
    );
  }
}
