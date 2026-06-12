import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class NoteDao {
  final AppDatabase _db;
  NoteDao(this._db);

  Future<List<Note>> getNotesByBook(int bookId) =>
      (_db.select(_db.notes)
            ..where((n) => n.bookId.equals(bookId))
            ..orderBy([
              (n) => OrderingTerm(expression: n.pageNumber, mode: OrderingMode.asc),
              (n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc),
            ]))
          .get();

  Stream<List<Note>> watchNotesByBook(int bookId) =>
      (_db.select(_db.notes)
            ..where((n) => n.bookId.equals(bookId))
            ..orderBy([
              (n) => OrderingTerm(expression: n.pageNumber, mode: OrderingMode.asc),
              (n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<int> insertNote(NotesCompanion note) => _db.into(_db.notes).insert(note);

  Future<int> updateNote(int id, NotesCompanion note) =>
      (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(note);

  Future<int> deleteNote(int id) =>
      (_db.delete(_db.notes)..where((n) => n.id.equals(id))).go();

  Future<List<Note>> searchNotes(int bookId, String query) =>
      (_db.select(_db.notes)
            ..where((n) => n.bookId.equals(bookId) & n.content.like('%$query%'))
            ..orderBy([
              (n) => OrderingTerm(expression: n.pageNumber, mode: OrderingMode.asc),
              (n) => OrderingTerm(expression: n.createdAt, mode: OrderingMode.desc),
            ]))
          .get();
}
