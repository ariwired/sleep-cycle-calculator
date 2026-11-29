/// How tired the user feels right now, which drives the estimated time it
/// takes to fall asleep (sleep onset latency).
///
/// Healthy adults usually take 10–20 minutes to fall asleep. Falling asleep in
/// under ~8 minutes is a common sign of sleep deprivation.
enum Tiredness {
  exhausted(5),
  tired(10),
  normal(15),
  notSleepy(30);

  const Tiredness(this.fallAsleepMinutes);

  /// Estimated minutes until the user actually falls asleep.
  final int fallAsleepMinutes;

  Duration get fallAsleepDelay => Duration(minutes: fallAsleepMinutes);

  /// Whether this level suggests the user may be sleep deprived.
  bool get suggestsSleepDeprivation => fallAsleepMinutes < 8;

  static Tiredness fromName(String? name, {Tiredness fallback = normal}) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
