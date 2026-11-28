import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatting.dart';
import '../core/theme.dart';
import '../data/csv_export.dart';
import '../data/history.dart';
import '../data/sleep_stats.dart';
import '../l10n/app_localizations.dart';
import 'sleep_entry_editor.dart';
import 'widgets/history_common.dart';
import 'widgets/sleep_bar_chart.dart';
import 'widgets/stats_widgets.dart';

class SleepHistoryScreen extends StatefulWidget {
  const SleepHistoryScreen({super.key});

  @override
  State<SleepHistoryScreen> createState() => _SleepHistoryScreenState();
}

class _SleepHistoryScreenState extends State<SleepHistoryScreen> {
  static const _ranges = [7, 14, 30];
  int _range = 7;

  Future<void> _onMenu(HistoryMenuAction action) async {
    final history = HistoryScope.read(context);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case HistoryMenuAction.export:
        await exportCsvFile(
          context,
          fileName: csvFileName(
            'sleep-history',
            AppServices.of(context).clock(),
          ),
          content: sleepHistoryToCsv(history.sleep),
        );
      case HistoryMenuAction.clear:
        final backup = history.sleep;
        final ok = await confirmDialog(
          context,
          title: l10n.clearSleepConfirmTitle,
          body: l10n.clearSleepConfirmBody(backup.length),
          confirmLabel: l10n.clear,
        );
        if (!ok || !mounted) return;
        await history.clearSleep();
        if (!mounted) return;
        showUndoSnackBar(
          context,
          message: l10n.historyCleared,
          onUndo: () => history.restoreSleep(backup),
        );
    }
  }

  void _delete(SleepEntry entry) {
    final history = HistoryScope.read(context);
    history.removeSleep(entry.id);
    showUndoSnackBar(
      context,
      message: AppLocalizations.of(context).entryDeleted,
      onUndo: () => history.restoreSleep([entry]),
    );
  }

  void _openEditor([SleepEntry? entry]) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SleepEntryEditor(entry: entry)),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = HistoryScope.of(context).sleep; // newest first

    // Chart and stats cover the last N nights, oldest → newest.
    final recent = all.take(_range).toList().reversed.toList();
    final stats = SleepStats.of(recent);

    Widget card(String title, String? subtitle, Widget child) => Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sleepHistoryTitle),
        actions: [HistoryMenu(enabled: all.isNotEmpty, onSelected: _onMenu)],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('addNightButton'),
        tooltip: l10n.addNight,
        onPressed: _openEditor,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: all.isEmpty
            ? HistoryEmptyState(
                icon: Icons.bedtime_outlined,
                title: l10n.sleepEmptyTitle,
                body: l10n.sleepEmptyBody,
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.lastNights,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: [
                              for (final r in _ranges)
                                ButtonSegment(value: r, label: Text('$r')),
                            ],
                            selected: {_range},
                            onSelectionChanged: (s) =>
                                setState(() => _range = s.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: StatTile(
                              label: l10n.statAverage,
                              value: formatDuration(stats.averageSleep),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: StatTile(
                              label: l10n.statGoal,
                              value: l10n.statGoalValue(
                                stats.nightsMeetingGoal,
                                stats.count,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: StatTile(
                              label: l10n.statBedtime,
                              value: stats.averageBedtimeMinutes == null
                                  ? '–'
                                  : MaterialLocalizations.of(
                                      context,
                                    ).formatTimeOfDay(
                                      TimeOfDay(
                                        hour:
                                            stats.averageBedtimeMinutes! ~/ 60,
                                        minute:
                                            stats.averageBedtimeMinutes! % 60,
                                      ),
                                      alwaysUse24HourFormat:
                                          MediaQuery.alwaysUse24HourFormatOf(
                                            context,
                                          ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      card(
                        l10n.chartTitle,
                        l10n.chartSubtitle,
                        SleepBarChart(entries: recent),
                      ),
                      const SizedBox(height: 12),
                      card(
                        l10n.qualityTitle,
                        null,
                        QualitySplitBar(counts: stats.qualityCounts),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.nightsHeading,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      for (final entry in all)
                        _NightTile(
                          key: ValueKey('night-${entry.id}'),
                          entry: entry,
                          onTap: () => _openEditor(entry),
                          onDismissed: () => _delete(entry),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _NightTile extends StatelessWidget {
  const _NightTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDismissed,
  });

  final SleepEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final q = entry.quality;
    final range =
        '${formatTime(context, entry.bedtime)} → '
        '${formatTime(context, entry.wakeTime)}';
    return Dismissible(
      key: ValueKey('dismiss-${entry.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: Icon(q.icon, color: q.color),
        title: Text(
          MaterialLocalizations.of(context).formatMediumDate(entry.bedtime),
        ),
        subtitle: Text(
          [
            '$range · ${formatDuration(entry.sleepDuration)} · ${q.label(l10n)}',
            if (entry.note.isNotEmpty) entry.note,
          ].join('\n'),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}
