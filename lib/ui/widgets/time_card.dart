import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// A large, tappable card showing a clock time with a label.
class TimeCard extends StatelessWidget {
  const TimeCard({
    super.key,
    required this.label,
    required this.timeText,
    required this.onTap,
    this.icon = Icons.schedule_rounded,
    this.isNow = false,
    this.onNow,
  });

  final String label;
  final String timeText;
  final VoidCallback onTap;
  final IconData icon;

  /// When true, shows "Now" instead of a specific time.
  final bool isNow;

  /// When provided, shows a "Now" button that resets the time.
  final VoidCallback? onNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isNow ? '${l10n.now} · $timeText' : timeText,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (onNow != null && !isNow)
                TextButton(onPressed: onNow, child: Text(l10n.now))
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.edit_rounded, color: scheme.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
