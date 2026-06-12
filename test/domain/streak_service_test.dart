import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/stats/domain/streak_service.dart';

void main() {
  late StreakService service;
  setUp(() => service = StreakService());

  group('calculateStreak', () {
    test('empty dates returns 0', () {
      expect(service.calculateStreak({}), 0);
    });
  });

  group('calculateLongestStreak', () {
    test('empty dates returns 0', () {
      expect(service.calculateLongestStreak({}), 0);
    });

    test('single day returns 1', () {
      final dates = {DateTime(2024, 1, 15)};
      expect(service.calculateLongestStreak(dates), 1);
    });

    test('consecutive days count correctly', () {
      final dates = {
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 2),
        DateTime(2024, 1, 3),
      };
      expect(service.calculateLongestStreak(dates), 3);
    });

    test('gaps break the streak', () {
      final dates = {
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 3),
        DateTime(2024, 1, 4),
      };
      expect(service.calculateLongestStreak(dates), 2);
    });
  });
}
