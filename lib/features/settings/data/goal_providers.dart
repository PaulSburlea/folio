import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import 'goal_dao.dart';

final goalDaoProvider = Provider<GoalDao>((ref) {
  final db = ref.watch(databaseProvider);
  return GoalDao(db);
});

final goalStreamProvider = StreamProvider<Goal?>((ref) {
  final dao = ref.watch(goalDaoProvider);
  return dao.watchGoal();
});
