/// Quality rating of a sleep option, based on the total time asleep.
///
/// Thresholds follow the AASM/SRS consensus (2015), which recommends that
/// adults sleep 7 or more hours per night on a regular basis.
enum SleepQuality {
  /// 7 hours or more: meets the recommendation.
  ideal,

  /// 6 hours up to (but not including) 7: below the recommendation.
  acceptable,

  /// Less than 6 hours.
  poor;

  static const Duration idealThreshold = Duration(hours: 7);
  static const Duration acceptableThreshold = Duration(hours: 6);

  static SleepQuality fromSleepDuration(Duration sleep) {
    if (sleep >= idealThreshold) return ideal;
    if (sleep >= acceptableThreshold) return acceptable;
    return poor;
  }
}
