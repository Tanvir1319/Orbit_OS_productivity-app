import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/daily_goal_entity.dart';
import '../../domain/repositories/daily_goals_repository.dart';
import '../datasources/daily_goals_local_datasource.dart';
import '../models/daily_goal_model.dart';

class DailyGoalsRepositoryImpl implements DailyGoalsRepository {
  const DailyGoalsRepositoryImpl(this._localDataSource);

  final DailyGoalsLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<DailyGoalEntity>>> getGoals() async {
    try {
      final models = await _localDataSource.getAllGoals();
      return Right(models.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, DailyGoalEntity>> addGoal(DailyGoalEntity goal) async {
    try {
      final saved = await _localDataSource.saveGoal(
        DailyGoalModel.fromEntity(goal),
      );
      return Right(saved.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, DailyGoalEntity>> toggleGoalCompletion(String id) async {
    try {
      final updated = await _localDataSource.toggleGoalCompletion(id);
      return Right(updated.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteGoal(String id) async {
    try {
      await _localDataSource.deleteGoal(id);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
