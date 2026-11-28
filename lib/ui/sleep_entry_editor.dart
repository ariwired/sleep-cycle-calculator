import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formatting.dart';
import '../data/history.dart';
import '../domain/sleep_calculator.dart';
import '../domain/tiredness.dart';
import '../l10n/app_localizations.dart';
import 'widgets/history_common.dart';
import 'widgets/quality_badge.dart';
import 'widgets/time_card.dart';
import 'widgets/tiredness_selector.dart';

/// Creates (entry == null) or edits a night in the sleep log.
class SleepEntryEditor extends StatefulWidget {
  const SleepEntryEditor({super.key, this.entry});

  final SleepEntry? entry;

  @override
  State<SleepEntryEditor> createState() => _SleepEntryEditorState();
}

class _SleepEntryEditorState extends State<SleepEntryEditor> {
  late DateTime _night; // calendar day of the bedtime
  late TimeOfDay _bed;
  late TimeOfDay _wake;
  late Tiredness _tiredness;
  late final TextEditingController _note;
  final String _newId = newHistoryId();
  bool _initialized = false;

  bool get _isNew => widget.entry == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final e = widget.entry;
    if (e != null) {
      _night = DateTime(e.bedtime.year, e.bedtime.month, e.bedtime.day);
      _bed = TimeOfDay.fromDateTime(e.bedtime);
      _wake = TimeOfDay.fromDateTime(e.wakeTime);
      _tiredness =
          e.tiredness ??
          Tiredness.values.firstWhere(
            (t) => t.fallAsleepMinutes == e.fallAsleepMinutes,
            orElse: () => Tiredness.normal,
          );
      _note = TextEditingController(text: e.note);
    } else {
      // Default: last night, 23:00 → 07:00.
      final now = AppServices.of(context).clock();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      _night = yesterday;
      _bed = const TimeOfDay(hour: 23, minute: 0);
      _wake = const TimeOfDay(hour: 7, minute: 0);
      _tiredness = SettingsScope.of(context).settings.defaultTiredness;
      _note = TextEditingController();
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  DateTime get _bedtime =>
      DateTime(_night.year, _night.month, _night.day, _bed.hour, _bed.minute);

  DateTime get _wakeTime =>
      nextOccurrence(hour: _wake.hour, minute: _wake.minute, after: _bedtime);

  SleepEntry get _draft {
    final base =
        widget.entry ??
        SleepEntry(
          id: _newId,
          bedtime: _bedtime,
          wakeTime: _wakeTime,
          fallAsleepMinutes: _tiredness.fallAsleepMinutes,
          cycleMinutes: SettingsScope.of(context).settings.cycleMinutes,
        );
    return base.copyWith(
      bedtime: _bedtime,
      wakeTime: _wakeTime,
      fallAsleepMinutes: _tiredness.fallAsleepMinutes,
      tiredness: _tiredness,
      note: _note.text.trim(),
    );
  }

  Future<void> _pickDate() async {
    final now = AppServices.of(context).clock();
    final picked = await showDatePicker(
      context: context,
      initialDate: _night,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day + 1),
    );
    if (picked != null) setState(() => _night = picked);
  }

  Future<void> _pickTime(TimeOfDay initial, ValueChanged<TimeOfDay> set) async {
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) setState(() => set(picked));
  }

  void _save() {
    HistoryScope.read(context).upsertSleep(_draft);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: l10n.deleteNightConfirm,
      confirmLabel: l10n.delete,
    );
    if (!ok || !mounted) return;
    final history = HistoryScope.read(context);
    final entry = widget.entry!;
    await history.removeSleep(entry.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final draft = _draft;
    final valid = draft.sleepDuration > Duration.zero;
    final cycles = draft.cycles;
    final cyclesText = cycles == cycles.roundToDouble()
        ? l10n.cycles(cycles.round())
        : l10n.cyclesApprox(cycles.toStringAsFixed(1));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.addNight : l10n.editNight),
        actions: [
          if (!_isNew)
            IconButton(
              key: const Key('deleteNightButton'),
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                TimeCard(
                  key: const Key('nightDateCard'),
                  label: l10n.nightOf,
                  icon: Icons.calendar_today_rounded,
                  timeText: MaterialLocalizations.of(context)
                      .formatMediumDate(_night),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 12),
                TimeCard(
                  key: const Key('editBedtimeCard'),
                  label: l10n.wentToBedAt,
                  icon: Icons.bed_rounded,
                  timeText: formatTime(context, _bedtime),
                  onTap: () => _pickTime(_bed, (t) => _bed = t),
                ),
                const SizedBox(height: 12),
                TimeCard(
                  key: const Key('editWakeCard'),
                  label: l10n.wokeUpAt,
                  icon: Icons.alarm_rounded,
                  timeText: formatTime(context, _wakeTime),
                  onTap: () => _pickTime(_wake, (t) => _wake = t),
                ),
                const SizedBox(height: 24),
                Text(l10n.tirednessLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                TirednessSelector(
                  value: _tiredness,
                  onChanged: (t) => setState(() => _tiredness = t),
                ),
                const SizedBox(height: 24),
                TextField(
                  key: const Key('noteField'),
                  controller: _note,
                  maxLength: SleepEntry.maxNoteLength,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.noteLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: valid
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.hoursOfSleep(
                                  formatDuration(draft.sleepDuration),
                                ),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cyclesText,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              QualityBadge(quality: draft.quality),
                            ],
                          )
                        : Text(
                            l10n.invalidSleep,
                            style: TextStyle(color: scheme.error),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const Key('saveNightButton'),
            onPressed: valid ? _save : null,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
        ),
      ),
    );
  }
}
