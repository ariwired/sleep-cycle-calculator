import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/calc_mode.dart';
import '../domain/sleep_calculator.dart';
import '../domain/sleep_quality.dart';
import '../domain/tiredness.dart';

int _idCounter = 0;

/// Unique-enough local id: creation time plus a per-run counter.
String newHistoryId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

DateTime? _parseDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// One night in the sleep log.
@immutable
class SleepEntry {
  const SleepEntry({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.fallAsleepMinutes,
    required this.cycleMinutes,
    this.tiredness,
    this.note = '',
  });

  /// Builds an entry from an option the user picked on the results screen.
  factory SleepEntry.fromOption(
    SleepOption option, {
    required int cycleMinutes,
    Tiredness? tiredness,
  }) => SleepEntry(
    id: newHistoryId(),
    bedtime: option.bedtime,
    wakeTime: option.wakeTime,
    fallAsleepMinutes: option.fallAsleepAt.difference(option.bedtime).inMinutes,
    cycleMinutes: cycleMinutes,
    tiredness: tiredness,
  );

  static const maxNoteLength = 200;

  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final int fallAsleepMinutes;
  final int cycleMinutes;
  final Tiredness? tiredness;
  final String note;

  DateTime get fallAsleepAt =>
      bedtime.add(Duration(minutes: fallAsleepMinutes));

  /// Time actually asleep (never negative).
  Duration get sleepDuration {
    final d = wakeTime.difference(fallAsleepAt);
    return d.isNegative ? Duration.zero : d;
  }

  SleepQuality get quality => SleepQuality.fromSleepDuration(sleepDuration);

  /// Number of cycles slept (may be fractional after a manual edit).
  double get cycles => sleepDuration.inMinutes / cycleMinutes;

  SleepEntry copyWith({
    DateTime? bedtime,
    DateTime? wakeTime,
    int? fallAsleepMinutes,
    Tiredness? tiredness,
    String? note,
  }) => SleepEntry(
    id: id,
    bedtime: bedtime ?? this.bedtime,
    wakeTime: wakeTime ?? this.wakeTime,
    fallAsleepMinutes: fallAsleepMinutes ?? this.fallAsleepMinutes,
    cycleMinutes: cycleMinutes,
    tiredness: tiredness ?? this.tiredness,
    note: note ?? this.note,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'bedtime': bedtime.toIso8601String(),
    'wakeTime': wakeTime.toIso8601String(),
    'fallAsleepMinutes': fallAsleepMinutes,
    'cycleMinutes': cycleMinutes,
    'tiredness': tiredness?.name,
    'note': note,
  };

  /// Returns `null` for malformed data instead of throwing.
  static SleepEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final bed = _parseDate(json['bedtime']);
    final wake = _parseDate(json['wakeTime']);
    final latency = json['fallAsleepMinutes'];
    final cycle = json['cycleMinutes'];
    if (bed == null || wake == null || latency is! int || cycle is! int) {
      return null;
    }
    if (cycle <= 0 || latency < 0 || !wake.isAfter(bed)) return null;
    final tiredness = json['tiredness'];
    final note = json['note'];
    return SleepEntry(
      id: json['id'] is String ? json['id'] as String : newHistoryId(),
      bedtime: bed,
      wakeTime: wake,
      fallAsleepMinutes: latency,
      cycleMinutes: cycle,
      tiredness: tiredness is String
          ? Tiredness.values.where((t) => t.name == tiredness).firstOrNull
          : null,
      note: note is String ? note : '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SleepEntry &&
      other.id == id &&
      other.bedtime == bedtime &&
      other.wakeTime == wakeTime &&
      other.fallAsleepMinutes == fallAsleepMinutes &&
      other.cycleMinutes == cycleMinutes &&
      other.tiredness == tiredness &&
      other.note == note;

  @override
  int get hashCode => Object.hash(
    id,
    bedtime,
    wakeTime,
    fallAsleepMinutes,
    cycleMinutes,
    tiredness,
    note,
  );
}

/// One press of "Calculate": the inputs, so the results can be rebuilt.
@immutable
class GenerationEntry {
  const GenerationEntry({
    required this.id,
    required this.createdAt,
    required this.mode,
    required this.time,
    required this.tiredness,
    required this.cycleMinutes,
    this.wakeBefore,
  });

  final String id;

  /// When the calculation was made (also the "now" it was made against).
  final DateTime createdAt;
  final CalcMode mode;

  /// Bedtime (wake-up mode) or wake-up time (bedtime mode).
  final DateTime time;
  final Tiredness tiredness;
  final int cycleMinutes;

  /// Latest wake-up time, only in wake-up mode.
  final DateTime? wakeBefore;

  SleepCalculator get calculator =>
      SleepCalculator(cycleLength: Duration(minutes: cycleMinutes));

  /// The options, recomputed exactly as they were shown.
  List<SleepOption> options() => switch (mode) {
    CalcMode.wakeUp => calculator.wakeTimesFor(
      bedtime: time,
      tiredness: tiredness,
      wakeBefore: wakeBefore,
    ),
    CalcMode.bedtime => calculator.bedtimesFor(
      wakeTime: time,
      tiredness: tiredness,
      notBefore: createdAt,
    ),
  };

  Map<String, Object?> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'mode': mode.name,
    'time': time.toIso8601String(),
    'tiredness': tiredness.name,
    'cycleMinutes': cycleMinutes,
    'wakeBefore': wakeBefore?.toIso8601String(),
  };

  static GenerationEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final created = _parseDate(json['createdAt']);
    final time = _parseDate(json['time']);
    final cycle = json['cycleMinutes'];
    if (created == null || time == null || cycle is! int || cycle <= 0) {
      return null;
    }
    return GenerationEntry(
      id: json['id'] is String ? json['id'] as String : newHistoryId(),
      createdAt: created,
      mode: CalcMode.fromName(json['mode'] as String?),
      time: time,
      tiredness: Tiredness.fromName(json['tiredness'] as String?),
      cycleMinutes: cycle,
      wakeBefore: _parseDate(json['wakeBefore']),
    );
  }
}

/// Persists both histories as JSON lists in shared preferences.
class HistoryRepository {
  HistoryRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kSleep = 'sleep_history_v1';
  static const _kGenerations = 'generation_history_v1';

  List<T> _load<T>(String key, T? Function(Object?) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map(parse).whereType<T>().toList();
    } on FormatException {
      return [];
    }
  }

  List<SleepEntry> loadSleep() => _load(_kSleep, SleepEntry.fromJson);

  List<GenerationEntry> loadGenerations() =>
      _load(_kGenerations, GenerationEntry.fromJson);

  Future<void> saveSleep(List<SleepEntry> entries) => _prefs.setString(
    _kSleep,
    jsonEncode([for (final e in entries) e.toJson()]),
  );

  Future<void> saveGenerations(List<GenerationEntry> entries) =>
      _prefs.setString(
        _kGenerations,
        jsonEncode([for (final e in entries) e.toJson()]),
      );
}

/// Holds both histories (newest first) and persists every change.
class HistoryController extends ChangeNotifier {
  HistoryController(this._repository)
    : _sleep = _repository.loadSleep()..sort(_byBedtimeDesc),
      _generations = _repository.loadGenerations()..sort(_byCreatedDesc);

  /// Oldest calculations are dropped beyond this many.
  static const maxGenerations = 100;

  final HistoryRepository _repository;
  final List<SleepEntry> _sleep;
  final List<GenerationEntry> _generations;

  static int _byBedtimeDesc(SleepEntry a, SleepEntry b) =>
      b.bedtime.compareTo(a.bedtime);
  static int _byCreatedDesc(GenerationEntry a, GenerationEntry b) =>
      b.createdAt.compareTo(a.createdAt);

  List<SleepEntry> get sleep => List.unmodifiable(_sleep);
  List<GenerationEntry> get generations => List.unmodifiable(_generations);

  Future<void> _saveSleep() {
    _sleep.sort(_byBedtimeDesc);
    notifyListeners();
    return _repository.saveSleep(_sleep);
  }

  Future<void> _saveGenerations() {
    _generations.sort(_byCreatedDesc);
    notifyListeners();
    return _repository.saveGenerations(_generations);
  }

  // Sleep log ---------------------------------------------------------------

  Future<void> addSleep(SleepEntry entry) {
    _sleep.add(entry);
    return _saveSleep();
  }

  /// Replaces the entry with the same id (or adds it if it is gone).
  Future<void> upsertSleep(SleepEntry entry) {
    final i = _sleep.indexWhere((e) => e.id == entry.id);
    if (i == -1) {
      _sleep.add(entry);
    } else {
      _sleep[i] = entry;
    }
    return _saveSleep();
  }

  Future<void> removeSleep(String id) {
    _sleep.removeWhere((e) => e.id == id);
    return _saveSleep();
  }

  Future<void> clearSleep() {
    _sleep.clear();
    return _saveSleep();
  }

  /// Puts back entries removed by a delete or clear ("Undo").
  Future<void> restoreSleep(List<SleepEntry> entries) {
    final ids = {for (final e in _sleep) e.id};
    _sleep.addAll(entries.where((e) => !ids.contains(e.id)));
    return _saveSleep();
  }

  // Calculations ------------------------------------------------------------

  Future<void> addGeneration(GenerationEntry entry) {
    _generations.insert(0, entry);
    _generations.sort(_byCreatedDesc);
    if (_generations.length > maxGenerations) {
      _generations.removeRange(maxGenerations, _generations.length);
    }
    return _saveGenerations();
  }

  Future<void> removeGeneration(String id) {
    _generations.removeWhere((e) => e.id == id);
    return _saveGenerations();
  }

  Future<void> clearGenerations() {
    _generations.clear();
    return _saveGenerations();
  }

  Future<void> restoreGenerations(List<GenerationEntry> entries) {
    final ids = {for (final e in _generations) e.id};
    _generations.addAll(entries.where((e) => !ids.contains(e.id)));
    return _saveGenerations();
  }
}
