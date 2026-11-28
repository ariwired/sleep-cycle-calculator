/// Which question the user is asking.
enum CalcMode {
  /// "I'm going to bed at X — when should I wake up?"
  wakeUp,

  /// "I need to wake up at X — when should I go to bed?"
  bedtime;

  static CalcMode fromName(String? name) =>
      values.firstWhere((m) => m.name == name, orElse: () => wakeUp);
}
