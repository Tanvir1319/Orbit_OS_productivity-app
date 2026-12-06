import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/error/exceptions.dart';
import '../models/daily_goal_model.dart';

abstract interface class DailyGoalsLocalDataSource {
  Future<List<DailyGoalModel>> getAllGoals();
  Future<DailyGoalModel> saveGoal(DailyGoalModel goal);
  Future<DailyGoalModel> toggleGoalCompletion(String id);
  Future<void> deleteGoal(String id);
}

class DailyGoalsLocalDataSourceImpl implements DailyGoalsLocalDataSource {
  DailyGoalsLocalDataSourceImpl(this._box);

  final Box<DailyGoalModel> _box;

  factory DailyGoalsLocalDataSourceImpl.fromHive() {
    return DailyGoalsLocalDataSourceImpl(
      Hive.box<DailyGoalModel>(HiveBoxes.dailyGoalsBox),
    );
  }

  @override
  Future<List<DailyGoalModel>> getAllGoals() async {
    try {
      final list = _box.values.toList()
        ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
      return list;
    } catch (e) {
      throw CacheException('Failed to read goals: $e');
    }
  }

  @override
  Future<DailyGoalModel> saveGoal(DailyGoalModel goal) async {
    try {
      await _box.put(goal.id, goal);
      return goal;
    } catch (e) {
      throw CacheException('Failed to save goal: $e');
    }
  }

  @override
  Future<DailyGoalModel> toggleGoalCompletion(String id) async {
    try {
      final existing = _box.get(id);
      if (existing == null) {
        throw const CacheException('Goal not found.');
      }
      final nextCompleted = !existing.isCompleted;
      final updated = DailyGoalModel(
        id: existing.id,
        title: existing.title,
        description: existing.description,
        isCompleted: nextCompleted,
        targetDate: existing.targetDate,
        streakCount: nextCompleted
            ? existing.streakCount + 1
            : (existing.streakCount > 0 ? existing.streakCount - 1 : 0),
        priority: existing.priority,
        startDate: existing.startDate,
        scheduledTime: existing.scheduledTime,
        category: existing.category,
        planningPeriod: existing.planningPeriod,
        subtasks: existing.subtasks,
      );
      await _box.put(id, updated);
      return updated;
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to toggle goal: $e');
    }
  }

  @override
  Future<void> deleteGoal(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException('Failed to delete goal: $e');
    }
  }
}
