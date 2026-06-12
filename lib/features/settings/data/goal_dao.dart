import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class GoalDao {
  final AppDatabase _db;
  GoalDao(this._db);

  Future<Goal?> getGoal() async {
    final goals = await _db.select(_db.goals).get();
    return goals.isNotEmpty ? goals.first : null;
  }

  Stream<Goal?> watchGoal() =>
      _db.select(_db.goals).watch().map((goals) => goals.isNotEmpty ? goals.first : null);

  Future<int> setGoal(GoalsCompanion goal) async {
    final existing = await _db.select(_db.goals).get();
    if (existing.isNotEmpty) {
      await (_db.update(_db.goals)..where((g) => g.id.equals(existing.first.id))).write(goal);
      return existing.first.id;
    }
    return _db.into(_db.goals).insert(goal);
  }

  Future<int> getYearlyBooksCount(int year) async {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    final books = await (_db.select(_db.books)
          ..where((b) => b.dateFinished.isBetweenValues(start, end))
          ..where((b) => b.shelf.equals(Shelf.read.index)))
        .get();
    return books.length;
  }
}
