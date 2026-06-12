import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import 'session_dao.dart';

final sessionDaoProvider = Provider<SessionDao>((ref) {
  final db = ref.watch(databaseProvider);
  return SessionDao(db);
});

final sessionStreamProvider = StreamProvider<List<ReadingSession>>((ref) {
  final dao = ref.watch(sessionDaoProvider);
  return dao.watchAllSessions();
});
