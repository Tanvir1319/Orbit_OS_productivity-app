import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/daily_goal_entity.dart';
import '../repositories/daily_goals_repository.dart';

class GetDailyGoalsUseCase implements UseCase<List<DailyGoalEntity>, NoParams> {
  const GetDailyGoalsUseCase(this._repository);

  final DailyGoalsRepository _repository;

  @override
  Future<Either<Failure, List<DailyGoalEntity>>> call(NoParams params) {
    return _repository.getGoals();
  }
}
