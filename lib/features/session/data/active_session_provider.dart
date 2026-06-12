import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;

import '../../../core/database/app_database.dart';
import '../../../core/theme/dark_mode_provider.dart';
import '../../library/data/book_providers.dart';
import 'session_providers.dart';

class ActiveSessionState {
  final int sessionId;
  final int bookId;
  final String bookTitle;
  final int startPage;
  final int elapsedSeconds;
  final DateTime updatedAt;
  final bool isRunning;
  final bool isPaused;

  ActiveSessionState({
    required this.sessionId,
    required this.bookId,
    required this.bookTitle,
    required this.startPage,
    this.elapsedSeconds = 0,
    DateTime? updatedAt,
    this.isRunning = false,
    this.isPaused = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  int get effectiveElapsed {
    if (isRunning && !isPaused) {
      return elapsedSeconds + DateTime.now().difference(updatedAt).inSeconds;
    }
    return elapsedSeconds;
  }

  ActiveSessionState copyWith({
    int? sessionId,
    int? bookId,
    String? bookTitle,
    int? startPage,
    int? elapsedSeconds,
    DateTime? updatedAt,
    bool? isRunning,
    bool? isPaused,
  }) {
    return ActiveSessionState(
      sessionId: sessionId ?? this.sessionId,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      startPage: startPage ?? this.startPage,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'bookId': bookId,
    'bookTitle': bookTitle,
    'startPage': startPage,
    'elapsedSeconds': elapsedSeconds,
    'updatedAt': updatedAt.toIso8601String(),
    'isRunning': isRunning,
    'isPaused': isPaused,
  };

  factory ActiveSessionState.fromJson(Map<String, dynamic> json) => ActiveSessionState(
    sessionId: json['sessionId'] as int,
    bookId: json['bookId'] as int,
    bookTitle: json['bookTitle'] as String,
    startPage: json['startPage'] as int,
    elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    isRunning: json['isRunning'] as bool? ?? false,
    isPaused: json['isPaused'] as bool? ?? false,
  );
}

final activeSessionProvider = NotifierProvider<ActiveSessionNotifier, ActiveSessionState?>(
  ActiveSessionNotifier.new,
);

class ActiveSessionNotifier extends Notifier<ActiveSessionState?> {
  @override
  ActiveSessionState? build() {
    _restoreFromPrefs();
    return null;
  }

  static const _prefsKey = 'active_session';

  void _saveToPrefs() {
    final prefs = ref.read(sharedPreferencesProvider);
    if (state == null) {
      prefs.remove(_prefsKey);
    } else {
      prefs.setString(_prefsKey, jsonEncode(state!.toJson()));
    }
  }

  void _restoreFromPrefs() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        state = ActiveSessionState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        prefs.remove(_prefsKey);
      }
    }
  }

  Future<void> start(int bookId, String bookTitle, int startPage) async {
    final dao = ref.read(sessionDaoProvider);
    final id = await dao.insertSession(ReadingSessionsCompanion(
      bookId: Value(bookId),
      startTime: Value(DateTime.now()),
      pagesStart: Value(startPage),
    ));
    state = ActiveSessionState(
      sessionId: id,
      bookId: bookId,
      bookTitle: bookTitle,
      startPage: startPage,
      elapsedSeconds: 0,
      isRunning: true,
      isPaused: false,
    );
    _saveToPrefs();
  }

  Future<void> pause() async {
    final s = state;
    if (s == null || !s.isRunning || s.isPaused) return;
    final elapsed = s.effectiveElapsed;
    final dao = ref.read(sessionDaoProvider);
    await dao.checkpoint(s.sessionId, s.startPage, elapsed);
    state = s.copyWith(
      elapsedSeconds: elapsed,
      updatedAt: DateTime.now(),
      isPaused: true,
    );
    _saveToPrefs();
  }

  Future<void> resume() async {
    final s = state;
    if (s == null || !s.isRunning || !s.isPaused) return;
    state = s.copyWith(
      updatedAt: DateTime.now(),
      isPaused: false,
    );
    _saveToPrefs();
  }

  void tick() {
    final s = state;
    if (s == null || !s.isRunning || s.isPaused) return;
    state = s.copyWith();
  }

  void checkpoint() {
    final s = state;
    if (s == null || !s.isRunning || s.isPaused) return;
    final now = DateTime.now();
    final totalMs = s.elapsedSeconds * 1000 + now.difference(s.updatedAt).inMilliseconds;
    state = s.copyWith(
      elapsedSeconds: totalMs ~/ 1000,
      updatedAt: now,
    );
    _saveToPrefs();
  }

  Future<void> end(int endPage) async {
    final s = state;
    if (s == null) return;
    final elapsed = s.effectiveElapsed;
    final dao = ref.read(sessionDaoProvider);
    final bookDao = ref.read(bookDaoProvider);

    await dao.endSession(s.sessionId, endPage, elapsed);

    try {
      final book = await bookDao.getBookById(s.bookId);
      if (book != null && book.totalPages > 0 && endPage >= book.totalPages) {
        await bookDao.moveToShelf(s.bookId, Shelf.read);
      } else {
        await bookDao.updateBook(s.bookId, BooksCompanion(
          currentPage: Value(endPage),
        ));
      }
    } catch (_) {}

    state = null;
    _saveToPrefs();
  }

  Future<void> discard() async {
    final s = state;
    if (s == null) return;
    final dao = ref.read(sessionDaoProvider);
    await dao.deleteSession(s.sessionId);
    state = null;
    _saveToPrefs();
  }
}
