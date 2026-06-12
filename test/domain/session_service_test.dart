import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/session/domain/session_service.dart';

void main() {
  late SessionService service;
  setUp(() => service = SessionService());

  group('computePagesRead', () {
    test('calculates pages correctly', () {
      expect(service.computePagesRead(100, 130), 30);
    });

    test('returns 0 when pagesEnd < pagesStart', () {
      expect(service.computePagesRead(100, 50), 0);
    });
  });

  group('computeReadingSpeed', () {
    test('30 pages in 1 hour = 30 pages/hr', () {
      expect(service.computeReadingSpeed(30, 3600), closeTo(30.0, 0.1));
    });

    test('returns 0 for zero duration', () {
      expect(service.computeReadingSpeed(30, 0), 0.0);
    });

    test('returns 0 for zero pages', () {
      expect(service.computeReadingSpeed(0, 3600), 0.0);
    });
  });

  group('formatDuration', () {
    test('formats seconds correctly', () {
      expect(service.formatDuration(3661), '1h 01m 01s');
    });

    test('returns zero for negative input', () {
      expect(service.formatDuration(-5), '0h 00m 00s');
    });
  });
}
