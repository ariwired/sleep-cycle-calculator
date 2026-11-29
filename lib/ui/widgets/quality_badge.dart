import 'package:flutter/material.dart';

import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../domain/sleep_quality.dart';
import '../../l10n/app_localizations.dart';

/// Colored pill with icon + text, so quality is never conveyed by color only.
class QualityBadge extends StatelessWidget {
  const QualityBadge({super.key, required this.quality});

  final SleepQuality quality;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = quality.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(quality.icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              quality.label(l10n),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
