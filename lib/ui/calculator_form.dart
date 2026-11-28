import 'package:flutter/material.dart';

import '../data/history.dart';
import '../domain/calc_mode.dart';
import '../domain/tiredness.dart';

/// State of the calculator form, lifted out of the screen so a past
/// calculation can be loaded back into it ("Edit" in the history).
class CalculatorForm extends ChangeNotifier {
  CalcMode _mode = CalcMode.wakeUp;
  TimeOfDay? _bedtime;
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  bool _wakeBeforeEnabled = false;
  TimeOfDay _wakeBefore = const TimeOfDay(hour: 7, minute: 0);
  Tiredness? _tiredness;

  CalcMode get mode => _mode;

  /// `null` means "now".
  TimeOfDay? get bedtime => _bedtime;
  TimeOfDay get wakeTime => _wakeTime;
  bool get wakeBeforeEnabled => _wakeBeforeEnabled;
  TimeOfDay get wakeBefore => _wakeBefore;

  /// `null` means "use the default from settings".
  Tiredness? get tiredness => _tiredness;

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  set mode(CalcMode v) => _set(() => _mode = v);
  set bedtime(TimeOfDay? v) => _set(() => _bedtime = v);
  set wakeTime(TimeOfDay v) => _set(() => _wakeTime = v);
  set wakeBeforeEnabled(bool v) => _set(() => _wakeBeforeEnabled = v);
  set wakeBefore(TimeOfDay v) => _set(() => _wakeBefore = v);
  set tiredness(Tiredness? v) => _set(() => _tiredness = v);

  /// Fills the form with the inputs of a past calculation.
  void load(GenerationEntry entry) => _set(() {
    _mode = entry.mode;
    _tiredness = entry.tiredness;
    final time = TimeOfDay.fromDateTime(entry.time);
    if (entry.mode == CalcMode.wakeUp) {
      _bedtime = time;
      _wakeBeforeEnabled = entry.wakeBefore != null;
      if (entry.wakeBefore != null) {
        _wakeBefore = TimeOfDay.fromDateTime(entry.wakeBefore!);
      }
    } else {
      _wakeTime = time;
    }
  });
}
