import 'package:flutter/material.dart';

import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../domain/sleep_quality.dart';
import '../../l10n/app_localizations.dart';

/// Label + value figure.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 2,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin segmented bar (one whole split into quality parts) + legend.
///
/// Status colors always come with their icon and label in the legend, so the
/// meaning never relies on color alone.
class QualitySplitBar extends StatelessWidget {
  const QualitySplitBar({super.key, required this.counts});

  final Map<SleepQuality, int> counts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    final parts = [
      for (final q in SleepQuality.values)
        if ((counts[q] ?? 0) > 0) q,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: [for (final q in parts) '${q.label(l10n)}: ${counts[q]}']
              .join(', '),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  for (var i = 0; i < parts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: counts[parts[i]]!,
                      child: ColoredBox(
                        color: parts[i].color,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // One legend row per quality: long labels ("Abaixo do recomendado")
        // must be able to wrap on narrow phones.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            for (final q in SleepQuality.values)
              Row(
                children: [
                  Icon(q.icon, size: 16, color: q.color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${q.label(l10n)} · ${counts[q] ?? 0}'
                      '${total == 0 ? '' : ' (${((counts[q] ?? 0) * 100 / total).round()}%)'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
