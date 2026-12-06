import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/daily_goal_entity.dart';
import '../repositories/daily_goals_repository.dart';

class ToggleDailyGoalUseCase implements UseCase<DailyGoalEntity, String> {
  const ToggleDailyGoalUseCase(this._repository);

  final DailyGoalsRepository _repository;

  @override
  Future<Either<Failure, DailyGoalEntity>> call(String id) {
    return _repository.toggleGoalCompletion(id);
  }
}
