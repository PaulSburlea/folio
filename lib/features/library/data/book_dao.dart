import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class BookDao {
  final AppDatabase _db;
  BookDao(this._db);

  Future<List<Book>> getAllBooks() => _db.select(_db.books).get();
  Stream<List<Book>> watchAllBooks() => _db.select(_db.books).watch();

  Future<List<Book>> getBooksByShelf(Shelf shelf) =>
      (_db.select(_db.books)..where((b) => b.shelf.equals(shelf.index))).get();
  Stream<List<Book>> watchBooksByShelf(Shelf shelf) =>
      (_db.select(_db.books)..where((b) => b.shelf.equals(shelf.index))).watch();

  Future<Book?> getBookById(int id) =>
      (_db.select(_db.books)..where((b) => b.id.equals(id))).getSingleOrNull();
  Stream<Book?> watchBookById(int id) =>
      (_db.select(_db.books)..where((b) => b.id.equals(id))).watchSingleOrNull();

  Future<int> insertBook(BooksCompanion book) => _db.into(_db.books).insert(book);

  Future<int> updateBook(int id, BooksCompanion book) =>
      (_db.update(_db.books)..where((b) => b.id.equals(id))).write(book);

  Future<int> deleteBook(int id) =>
      (_db.delete(_db.books)..where((b) => b.id.equals(id))).go();

  Future<List<Book>> searchBooks(String query) =>
      (_db.select(_db.books)
            ..where((b) => b.title.like('%$query%') | b.author.like('%$query%')))
          .get();

  Future<Book?> getBookByIsbn(String isbn) =>
      (_db.select(_db.books)..where((b) => b.isbn.equals(isbn))).getSingleOrNull();

  Future<Map<int, int>> getBooksFinishedByMonth(int year) async {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    final books = await (_db.select(_db.books)
          ..where((b) => b.dateFinished.isBetweenValues(start, end))
          ..where((b) => b.shelf.equals(Shelf.read.index)))
        .get();

    final result = <int, int>{};
    for (final b in books) {
      if (b.dateFinished != null) {
        final month = b.dateFinished!.month;
        result[month] = (result[month] ?? 0) + 1;
      }
    }
    return result;
  }

  Future<void> moveToShelf(int bookId, Shelf newShelf) async {
    final now = DateTime.now();
    await (_db.update(_db.books)..where((b) => b.id.equals(bookId))).write(
      BooksCompanion(
        shelf: Value(newShelf),
        dateStarted: newShelf == Shelf.reading ? Value(now) : const Value(null),
        dateFinished: newShelf == Shelf.read ? Value(now) : const Value(null),
      ),
    );
  }
}
