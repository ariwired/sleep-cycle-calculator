import '../domain/calc_mode.dart';
import 'history.dart';

/// UTF-8 byte order mark so Excel opens accented text correctly.
const csvBom = '﻿';

/// Escapes one CSV field (RFC 4180) and neutralizes spreadsheet formulas.
///
/// Free text (the note) could start with `=`, `+`, `-`, `@`, tab or CR,
/// which spreadsheet apps would evaluate as a formula ("CSV injection").
/// Such values are prefixed with `'` so they are shown as plain text.
String csvField(Object? value) {
  var s = value?.toString() ?? '';
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp(r'[",\r\n]'))) {
    s = '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

String _row(List<Object?> fields) => fields.map(csvField).join(',');

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _time(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:'
    '${d.minute.toString().padLeft(2, '0')}';

String _dateTime(DateTime d) => '${_date(d)} ${_time(d)}';

/// Sleep log as CSV, oldest night first.
String sleepHistoryToCsv(List<SleepEntry> entries) {
  final sorted = [...entries]..sort((a, b) => a.bedtime.compareTo(b.bedtime));
  final lines = [
    _row([
      'bed_date',
      'bedtime',
      'fall_asleep_min',
      'wake_date',
      'wake_time',
      'sleep_min',
      'sleep_hours',
      'cycles',
      'cycle_min',
      'quality',
      'tiredness',
      'note',
    ]),
    for (final e in sorted)
      _row([
        _date(e.bedtime),
        _time(e.bedtime),
        e.fallAsleepMinutes,
        _date(e.wakeTime),
        _time(e.wakeTime),
        e.sleepDuration.inMinutes,
        (e.sleepDuration.inMinutes / 60).toStringAsFixed(2),
        e.cycles.toStringAsFixed(1),
        e.cycleMinutes,
        e.quality.name,
        e.tiredness?.name ?? '',
        e.note,
      ]),
  ];
  return '$csvBom${lines.join('\r\n')}\r\n';
}

/// Calculation history as CSV, oldest first.
String generationsToCsv(List<GenerationEntry> entries) {
  final sorted = [...entries]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final lines = [
    _row([
      'created_at',
      'mode',
      'bedtime',
      'wake_time',
      'wake_before',
      'tiredness',
      'cycle_min',
      'options',
    ]),
    for (final e in sorted)
      _row([
        _dateTime(e.createdAt),
        e.mode.name,
        e.mode == CalcMode.wakeUp ? _dateTime(e.time) : '',
        e.mode == CalcMode.bedtime ? _dateTime(e.time) : '',
        e.wakeBefore == null ? '' : _dateTime(e.wakeBefore!),
        e.tiredness.name,
        e.cycleMinutes,
        e
            .options()
            .map(
              (o) =>
                  '${o.cycles}:${_time(e.mode == CalcMode.wakeUp ? o.wakeTime : o.bedtime)}',
            )
            .join(' '),
      ]),
  ];
  return '$csvBom${lines.join('\r\n')}\r\n';
}

/// "sleep-history-2026-11-28.csv"
String csvFileName(String prefix, DateTime now) => '$prefix-${_date(now)}.csv';
