import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class SessionDao {
  final AppDatabase _db;
  SessionDao(this._db);

  Future<List<ReadingSession>> getSessionsByBook(int bookId) =>
      (_db.select(_db.readingSessions)
            ..where((s) => s.bookId.equals(bookId))
            ..orderBy([(s) => OrderingTerm(expression: s.startTime, mode: OrderingMode.desc)]))
          .get();

  Future<List<ReadingSession>> getAllSessions() =>
      _db.select(_db.readingSessions).get();

  Stream<List<ReadingSession>> watchSessionsByBook(int bookId) =>
      (_db.select(_db.readingSessions)
            ..where((s) => s.bookId.equals(bookId))
            ..orderBy([(s) => OrderingTerm(expression: s.startTime, mode: OrderingMode.desc)]))
          .watch();

  Future<ReadingSession?> getActiveSession(int bookId) =>
      (_db.select(_db.readingSessions)
            ..where((s) => s.bookId.equals(bookId) & s.endTime.isNull()))
          .getSingleOrNull();

  Future<int> insertSession(ReadingSessionsCompanion session) =>
      _db.into(_db.readingSessions).insert(session);

  Future<void> checkpoint(int sessionId, int pagesEnd, int durationSeconds) async {
    await (_db.update(_db.readingSessions)..where((s) => s.id.equals(sessionId))).write(
      ReadingSessionsCompanion(
        pagesEnd: Value(pagesEnd),
        durationSeconds: Value(durationSeconds),
      ),
    );
  }

  Future<void> endSession(int sessionId, int pagesEnd, int durationSeconds) async {
    await (_db.update(_db.readingSessions)..where((s) => s.id.equals(sessionId))).write(
      ReadingSessionsCompanion(
        endTime: Value(DateTime.now()),
        pagesEnd: Value(pagesEnd),
        durationSeconds: Value(durationSeconds),
      ),
    );
  }

  Future<void> deleteSession(int sessionId) =>
      (_db.delete(_db.readingSessions)..where((s) => s.id.equals(sessionId))).go();

  Future<int> getTodayMinutes() async {
    final start = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final end = start.add(const Duration(days: 1));
    final sessions = await (_db.select(_db.readingSessions)
          ..where((s) => s.startTime.isBetweenValues(start, end))
          ..where((s) => s.durationSeconds.isNotNull()))
        .get();
    return sessions.fold<int>(0, (sum, s) => sum + (s.durationSeconds ?? 0)) ~/ 60;
  }

  Future<Set<DateTime>> getSessionDates() async {
    final sessions = await (_db.select(_db.readingSessions)
          ..where((s) => s.endTime.isNotNull()))
        .get();
    return sessions.map((s) => DateTime(s.startTime.year, s.startTime.month, s.startTime.day)).toSet();
  }

  int calculateStreak(Set<DateTime> sessionDates) {
    final sorted = sessionDates.toList()..sort();
    if (sorted.isEmpty) return 0;

    int streak = 0;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    var checkDate = todayDate;

    while (sorted.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    if (streak == 0 && sorted.contains(todayDate.subtract(const Duration(days: 1)))) {
      checkDate = todayDate.subtract(const Duration(days: 1));
      while (sorted.contains(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
    }

    return streak;
  }

  int calculateLongestStreak(Set<DateTime> sessionDates) {
    final sorted = sessionDates.toList()..sort();
    if (sorted.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }

    return longest;
  }

  Stream<List<ReadingSession>> watchAllSessions() =>
      _db.select(_db.readingSessions).watch();

  Future<List<ReadingSession>> getSessionsInRange(DateTime start, DateTime end) async {
    return (_db.select(_db.readingSessions)
          ..where((s) => s.startTime.isBetweenValues(start, end))
          ..where((s) => s.durationSeconds.isNotNull() & s.pagesEnd.isNotNull()))
        .get();
  }

  Future<Map<DateTime, int>> getPagesPerDay({required DateTime start, required DateTime end}) async {
    final sessions = await (_db.select(_db.readingSessions)
          ..where((s) => s.startTime.isBetweenValues(start, end))
          ..where((s) => s.pagesEnd.isNotNull() & s.pagesStart.isNotNull()))
        .get();

    final result = <DateTime, int>{};
    for (final s in sessions) {
      final day = DateTime(s.startTime.year, s.startTime.month, s.startTime.day);
      final pages = (s.pagesEnd ?? s.pagesStart) - s.pagesStart;
      result[day] = (result[day] ?? 0) + pages;
    }
    return result;
  }
}
