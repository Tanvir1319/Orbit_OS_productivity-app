import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../repositories/daily_goals_repository.dart';

class DeleteDailyGoalUseCase implements UseCase<Unit, String> {
  const DeleteDailyGoalUseCase(this._repository);

  final DailyGoalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) {
    return _repository.deleteGoal(id);
  }
}
