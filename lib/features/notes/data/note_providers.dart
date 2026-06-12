import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import 'note_dao.dart';

final noteDaoProvider = Provider<NoteDao>((ref) {
  final db = ref.watch(databaseProvider);
  return NoteDao(db);
});
