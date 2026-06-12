import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/database/app_database.dart';
import 'package:folio/features/library/domain/library_service.dart';

void main() {
  late LibraryService service;
  setUp(() => service = LibraryService());

  group('shouldFinishBook', () {
    test('returns true when currentPage >= totalPages', () {
      expect(service.shouldFinishBook(300, 300), isTrue);
      expect(service.shouldFinishBook(350, 300), isTrue);
    });

    test('returns false when not done', () {
      expect(service.shouldFinishBook(250, 300), isFalse);
    });

    test('returns false when totalPages is 0', () {
      expect(service.shouldFinishBook(0, 0), isFalse);
    });
  });

  group('determineTargetShelf', () {
    test('returns read when book is finished', () {
      expect(service.determineTargetShelf(300, 300), Shelf.read);
    });

    test('returns reading when book is not finished', () {
      expect(service.determineTargetShelf(200, 300), Shelf.reading);
    });
  });
}
