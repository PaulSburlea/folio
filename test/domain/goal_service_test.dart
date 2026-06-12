import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/settings/domain/goal_service.dart';

void main() {
  late GoalService service;
  setUp(() => service = GoalService());

  group('dailyProgress', () {
    test('25 min out of 30 = ~0.83', () {
      expect(service.dailyProgress(25, 30), closeTo(0.833, 0.01));
    });

    test('clamps to 1.0 when over goal', () {
      expect(service.dailyProgress(40, 30), 1.0);
    });

    test('returns 0 when goal is 0', () {
      expect(service.dailyProgress(25, 0), 0.0);
    });
  });

  group('yearlyProgress', () {
    test('5 books out of 20 = 0.25', () {
      expect(service.yearlyProgress(5, 20), 0.25);
    });
  });

  group('isDailyGoalMet', () {
    test('returns true when at goal', () {
      expect(service.isDailyGoalMet(30, 30), isTrue);
    });

    test('returns false when below goal', () {
      expect(service.isDailyGoalMet(20, 30), isFalse);
    });
  });
}
