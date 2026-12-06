import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/daily_goal_entity.dart';
import '../repositories/daily_goals_repository.dart';

class AddDailyGoalUseCase implements UseCase<DailyGoalEntity, DailyGoalEntity> {
  const AddDailyGoalUseCase(this._repository);

  final DailyGoalsRepository _repository;

  @override
  Future<Either<Failure, DailyGoalEntity>> call(DailyGoalEntity params) {
    if (params.title.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Task title cannot be empty.')),
      );
    }
    return _repository.addGoal(params);
  }
}
