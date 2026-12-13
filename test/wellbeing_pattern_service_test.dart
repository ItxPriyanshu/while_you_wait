import 'package:flutter_test/flutter_test.dart';
import 'package:while_you_wait/features/wellbeing/domain/wellbeing_check_in.dart';
import 'package:while_you_wait/features/wellbeing/domain/wellbeing_pattern_service.dart';

void main() {
  final service = WellbeingPatternService();

  test('same, same, worse creates a human review pattern', () {
    final result = service.evaluate(const [
      WellbeingCheckIn(day: 1, feeling: CheckInFeeling.same),
      WellbeingCheckIn(day: 4, feeling: CheckInFeeling.same),
      WellbeingCheckIn(day: 6, feeling: CheckInFeeling.worse),
    ]);

    expect(result.needsReview, isTrue);
    expect(result.isSlipping, isTrue);
    expect(result.isUrgent, isFalse);
  });

  test('an urgent response is flagged separately', () {
    final result = service.evaluate(const [
      WellbeingCheckIn(day: 1, feeling: CheckInFeeling.urgent),
    ]);

    expect(result.needsReview, isTrue);
    expect(result.isUrgent, isTrue);
  });

  test('a same response does not create an alert', () {
    final result = service.evaluate(const [
      WellbeingCheckIn(day: 1, feeling: CheckInFeeling.same),
    ]);

    expect(result.needsReview, isFalse);
    expect(result.isSlipping, isFalse);
  });
}
