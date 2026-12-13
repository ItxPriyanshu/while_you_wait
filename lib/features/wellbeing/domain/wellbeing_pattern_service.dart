import 'wellbeing_check_in.dart';

class WellbeingPattern {
  const WellbeingPattern({
    required this.needsReview,
    required this.isUrgent,
    required this.isSlipping,
    required this.message,
  });

  final bool needsReview;
  final bool isUrgent;
  final bool isSlipping;
  final String message;
}

class WellbeingPatternService {
  WellbeingPattern evaluate(List<WellbeingCheckIn> checkIns) {
    if (checkIns.isEmpty) {
      return const WellbeingPattern(
        needsReview: false,
        isUrgent: false,
        isSlipping: false,
        message: 'No check-ins yet.',
      );
    }

    final latest = checkIns.last.feeling;
    if (latest == CheckInFeeling.urgent) {
      return const WellbeingPattern(
        needsReview: true,
        isUrgent: true,
        isSlipping: false,
        message: 'Urgent support requested. Contact the student promptly.',
      );
    }

    final recentCheckIns = checkIns.length >= 3
        ? checkIns.sublist(checkIns.length - 3)
        : const <WellbeingCheckIn>[];
    final hasSlippingPattern =
        recentCheckIns.length == 3 &&
        recentCheckIns[0].feeling == CheckInFeeling.same &&
        recentCheckIns[1].feeling == CheckInFeeling.same &&
        recentCheckIns[2].feeling == CheckInFeeling.worse;

    if (latest == CheckInFeeling.worse) {
      return WellbeingPattern(
        needsReview: true,
        isUrgent: false,
        isSlipping: hasSlippingPattern,
        message: hasSlippingPattern
            ? 'A change in responses needs human review today.'
            : 'A worse response needs human review today.',
      );
    }

    return const WellbeingPattern(
      needsReview: false,
      isUrgent: false,
      isSlipping: false,
      message: 'Continue regular check-ins.',
    );
  }
}
