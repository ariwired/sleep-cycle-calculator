import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatting.dart';
import '../core/theme.dart';
import '../data/history.dart';
import '../domain/calc_mode.dart';
import '../domain/sleep_calculator.dart';
import '../domain/sleep_quality.dart';
import '../l10n/app_localizations.dart';
import 'widgets/sleep_option_card.dart';

/// Opens the results of a calculation (new or from the history).
Future<void> openResults(BuildContext context, GenerationEntry entry) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ResultsScreen(entry: entry)),
    );

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.entry});

  final GenerationEntry entry;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final List<SleepOption> _options;
  SleepOption? _selected;

  /// Options already added to the sleep log from this screen.
  final Set<SleepOption> _added = {};

  GenerationEntry get entry => widget.entry;
  bool get _isWakeUp => entry.mode == CalcMode.wakeUp;

  @override
  void initState() {
    super.initState();
    final options = entry.options();
    // Most sleep first, so the best options are on top.
    _options = _isWakeUp ? options.reversed.toList() : options;
  }

  Future<void> _setAlarm(DateTime time) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await AppServices.of(context).alarmLauncher
        .setAlarm(time, message: l10n.alarmMessage);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.alarmError)));
    }
  }

  void _addToHistory() {
    final option = _selected;
    if (option == null || _added.contains(option)) return;
    final l10n = AppLocalizations.of(context);
    HistoryScope.read(context).addSleep(
      SleepEntry.fromOption(
        option,
        cycleMinutes: entry.cycleMinutes,
        tiredness: entry.tiredness,
      ),
    );
    setState(() => _added.add(option));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.addedToHistory)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final best = entry.wakeBefore != null
        ? SleepCalculator.best(_options)
        : null;
    final subtitleStyle = theme.textTheme.bodyLarge?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final subtitle = _isWakeUp
        ? l10n.resultsWakeSubtitle(
            formatTime(context, entry.time),
            formatTime(
              context,
              entry.time.add(entry.tiredness.fallAsleepDelay),
            ),
          )
        : l10n.resultsBedSubtitle(
            formatTime(context, entry.time),
            entry.tiredness.fallAsleepMinutes,
          );

    final selected = _selected;
    final alreadyAdded = selected != null && _added.contains(selected);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isWakeUp ? l10n.resultsWakeTitle : l10n.resultsBedTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Text(subtitle, style: subtitleStyle),
                if (entry.wakeBefore != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.resultsWindow(formatTime(context, entry.wakeBefore!)),
                    style: subtitleStyle,
                  ),
                ],
                if (_options.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(l10n.selectOptionHint, style: subtitleStyle),
                ],
                const SizedBox(height: 20),
                if (_options.isEmpty)
                  _EmptyState(
                    message: _isWakeUp
                        ? l10n.noOptionsWindow(
                            formatTime(context, entry.wakeBefore!),
                          )
                        : l10n.noOptionsBedtime,
                  )
                else ...[
                  for (final option in _options) ...[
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
      bottomNavigationBar: _options.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  key: const Key('addToHistoryButton'),
                  onPressed: selected == null || alreadyAdded
                      ? null
                      : _addToHistory,
                  icon: Icon(
                    alreadyAdded
                        ? Icons.check_rounded
                        : Icons.playlist_add_rounded,
                  ),
                  label: Text(
                    alreadyAdded ? l10n.addedToHistory : l10n.addToHistory,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildCard(BuildContext context, SleepOption option, bool isBest) {
    final time = _isWakeUp ? option.wakeTime : option.bedtime;
    final alarm = AppServices.of(context).alarmLauncher;
    return SleepOptionCard(
      key: ValueKey('option-${option.cycles}'),
      option: option,
      time: time,
      isBest: isBest,
      selected: option == _selected,
      onTap: () =>
          setState(() => _selected = option == _selected ? null : option),
      showNextDay: !isSameDay(time, entry.createdAt),
      onSetAlarm: _isWakeUp && alarm.isSupported
          ? () => _setAlarm(option.wakeTime)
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
