import '../../../core/database/app_database.dart';

class LibraryService {
  bool shouldFinishBook(int currentPage, int totalPages) =>
    currentPage >= totalPages && totalPages > 0;

  Shelf determineTargetShelf(int currentPage, int totalPages) {
    if (shouldFinishBook(currentPage, totalPages)) return Shelf.read;
    return Shelf.reading;
  }

  DateTime? computeDateStarted(Shelf fromShelf, Shelf toShelf, DateTime now) {
    if (fromShelf != Shelf.reading && toShelf == Shelf.reading) return now;
    return null;
  }

  DateTime? computeDateFinished(Shelf fromShelf, Shelf toShelf, DateTime now) {
    if (fromShelf != Shelf.read && toShelf == Shelf.read) return now;
    return null;
  }
}
