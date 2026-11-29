import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatting.dart';
import '../data/csv_export.dart';
import '../data/history.dart';
import '../domain/calc_mode.dart';
import '../domain/sleep_calculator.dart';
import '../l10n/app_localizations.dart';
import 'results_screen.dart';
import 'widgets/history_common.dart';

enum _ItemAction { open, edit, delete }

/// Every press of "Calculate", newest first.
class GenerationHistoryScreen extends StatelessWidget {
  const GenerationHistoryScreen({super.key, required this.onEdit});

  /// Loads a past calculation back into the calculator form.
  final ValueChanged<GenerationEntry> onEdit;

  Future<void> _onMenu(BuildContext context, HistoryMenuAction action) async {
    final history = HistoryScope.read(context);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case HistoryMenuAction.export:
        await exportCsvFile(
          context,
          fileName: csvFileName(
            'calculation-history',
            AppServices.of(context).clock(),
          ),
          content: generationsToCsv(history.generations),
        );
      case HistoryMenuAction.clear:
        final backup = history.generations;
        final ok = await confirmDialog(
          context,
          title: l10n.clearGenerationsConfirmTitle,
          body: l10n.clearGenerationsConfirmBody(backup.length),
          confirmLabel: l10n.clear,
        );
        if (!ok || !context.mounted) return;
        await history.clearGenerations();
        if (!context.mounted) return;
        showUndoSnackBar(
          context,
          message: l10n.historyCleared,
          onUndo: () => history.restoreGenerations(backup),
        );
    }
  }

  void _delete(BuildContext context, GenerationEntry entry) {
    final history = HistoryScope.read(context);
    history.removeGeneration(entry.id);
    showUndoSnackBar(
      context,
      message: AppLocalizations.of(context).entryDeleted,
      onUndo: () => history.restoreGenerations([entry]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = HistoryScope.of(context).generations;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.generationHistoryTitle),
        actions: [
          HistoryMenu(
            enabled: items.isNotEmpty,
            onSelected: (a) => _onMenu(context, a),
          ),
        ],
      ),
      body: SafeArea(
        child: items.isEmpty
            ? HistoryEmptyState(
                icon: Icons.history_rounded,
                title: l10n.generationsEmptyTitle,
                body: l10n.generationsEmptyBody,
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final entry = items[i];
                      return _GenerationTile(
                        key: ValueKey('generation-${entry.id}'),
                        entry: entry,
                        onOpen: () => openResults(context, entry),
                        onEdit: () => onEdit(entry),
                        onDelete: () => _delete(context, entry),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}

class _GenerationTile extends StatelessWidget {
  const _GenerationTile({
    super.key,
    required this.entry,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final GenerationEntry entry;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final material = MaterialLocalizations.of(context);
    final isWakeUp = entry.mode == CalcMode.wakeUp;
    final time = formatTime(context, entry.time);

    final best = SleepCalculator.best(entry.options());
    final bestText = best == null
        ? l10n.generationNone
        : l10n.generationBest(
            formatTime(context, isWakeUp ? best.wakeTime : best.bedtime),
            l10n.cycles(best.cycles),
          );
    final created =
        '${material.formatShortMonthDay(entry.createdAt)}, '
        '${formatTime(context, entry.createdAt)}';
    final details = [
      created,
      entry.tiredness.label(l10n),
      l10n.cycleLengthShort(entry.cycleMinutes),
      if (entry.wakeBefore != null)
        l10n.resultsWindow(formatTime(context, entry.wakeBefore!)),
    ].join(' · ');

    return Dismissible(
      key: ValueKey('dismiss-${entry.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          foregroundColor: scheme.onSecondaryContainer,
          child: Icon(
            isWakeUp ? Icons.wb_twilight_rounded : Icons.nights_stay_rounded,
          ),
        ),
        title: Text(
          isWakeUp
              ? l10n.generationWakeTitle(time)
              : l10n.generationBedTitle(time),
        ),
        subtitle: Text('$bestText\n$details'),
        isThreeLine: true,
        onTap: onOpen,
        trailing: PopupMenuButton<_ItemAction>(
          tooltip: l10n.moreOptions,
          onSelected: (a) => switch (a) {
            _ItemAction.open => onOpen(),
            _ItemAction.edit => onEdit(),
            _ItemAction.delete => onDelete(),
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _ItemAction.open,
              child: ListTile(
                leading: const Icon(Icons.open_in_new_rounded),
                title: Text(l10n.open),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: _ItemAction.edit,
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.edit),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: _ItemAction.delete,
              child: ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.delete),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
