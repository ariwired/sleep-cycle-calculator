import 'package:flutter/material.dart';

import '../../app.dart';
import '../../l10n/app_localizations.dart';

/// Asks before a destructive action. Returns `true` when confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirmButton'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shares a CSV through the platform and reports failures.
Future<void> exportCsvFile(
  BuildContext context, {
  required String fileName,
  required String content,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = await AppServices.of(context).exporter
      .exportCsv(fileName: fileName, content: content);
  if (!ok) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
  }
}

/// Shows a snackbar with an "Undo" action.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: l10n.undo, onPressed: onUndo),
      ),
    );
}

enum HistoryMenuAction { export, clear }

/// App bar overflow menu with "Export CSV" and "Clear history".
class HistoryMenu extends StatelessWidget {
  const HistoryMenu({
    super.key,
    required this.enabled,
    required this.onSelected,
  });

  final bool enabled;
  final ValueChanged<HistoryMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<HistoryMenuAction>(
      key: const Key('historyMenu'),
      tooltip: l10n.moreOptions,
      enabled: enabled,
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: HistoryMenuAction.export,
          child: ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.exportCsv),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: HistoryMenuAction.clear,
          child: ListTile(
            leading: const Icon(Icons.delete_sweep_outlined),
            title: Text(l10n.clearHistory),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

/// Centered icon + title + explanation for an empty list.
class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              body,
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
