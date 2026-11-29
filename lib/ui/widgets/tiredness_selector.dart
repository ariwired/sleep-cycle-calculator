import 'package:flutter/material.dart';

import '../../core/formatting.dart';
import '../../domain/tiredness.dart';
import '../../l10n/app_localizations.dart';

/// Choice chips to pick how tired the user feels.
class TirednessSelector extends StatelessWidget {
  const TirednessSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.showDetails = true,
  });

  final Tiredness value;
  final ValueChanged<Tiredness> onChanged;

  /// Shows the fall-asleep estimate and the sleep deprivation hint.
  final bool showDetails;

  static IconData iconFor(Tiredness t) => switch (t) {
    Tiredness.exhausted => Icons.battery_alert_rounded,
    Tiredness.tired => Icons.battery_2_bar_rounded,
    Tiredness.normal => Icons.battery_4_bar_rounded,
    Tiredness.notSleepy => Icons.battery_full_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in Tiredness.values)
              ChoiceChip(
                avatar: Icon(iconFor(t), size: 18),
                label: Text(t.label(l10n)),
                selected: t == value,
                showCheckmark: false,
                onSelected: (_) => onChanged(t),
              ),
          ],
        ),
        if (showDetails) ...[
          const SizedBox(height: 12),
          Text(
            l10n.fallAsleepMinutes(value.fallAsleepMinutes),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: value.suggestsSleepDeprivation
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _Hint(text: l10n.exhaustedHint),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
