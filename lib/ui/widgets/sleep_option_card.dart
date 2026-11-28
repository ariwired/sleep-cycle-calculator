import 'package:flutter/material.dart';

import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../domain/sleep_calculator.dart';
import '../../l10n/app_localizations.dart';
import 'quality_badge.dart';

/// One result row: the main time, number of cycles, sleep duration and quality.
class SleepOptionCard extends StatelessWidget {
  const SleepOptionCard({
    super.key,
    required this.option,
    required this.time,
    required this.showNextDay,
    this.isBest = false,
    this.onSetAlarm,
  });

  final SleepOption option;

  /// The time to highlight (wake time or bedtime, depending on the mode).
  final DateTime time;
  final bool showNextDay;
  final bool isBest;
  final VoidCallback? onSetAlarm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = option.quality.color;
    final timeText = formatTime(context, time);
    final details =
        '${l10n.cycles(option.cycles)} · '
        '${l10n.hoursOfSleep(formatDuration(option.sleepDuration))}';

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isBest
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isBest) ...[
                            Text(
                              l10n.bestOption.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                timeText,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                              if (showNextDay)
                                Text(
                                  l10n.nextDay,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            details,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          QualityBadge(quality: option.quality),
                        ],
                      ),
                    ),
                    if (onSetAlarm != null)
                      IconButton(
                        tooltip: l10n.setAlarm,
                        icon: const Icon(Icons.alarm_add_rounded),
                        color: scheme.primary,
                        onPressed: onSetAlarm,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
