import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_goal_entity.dart';

/// Pure-Dart repository contract for Daily/Weekly/Monthly/Quarterly/Half-Yearly/Yearly tasks.
abstract interface class DailyGoalsRepository {
  Future<Either<Failure, List<DailyGoalEntity>>> getGoals();
  Future<Either<Failure, DailyGoalEntity>> addGoal(DailyGoalEntity goal);
  Future<Either<Failure, DailyGoalEntity>> toggleGoalCompletion(String id);
  Future<Either<Failure, Unit>> deleteGoal(String id);
}
