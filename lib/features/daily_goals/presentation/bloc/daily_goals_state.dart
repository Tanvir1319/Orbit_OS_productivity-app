import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../domain/entities/daily_goal_entity.dart';
import 'daily_goals_event.dart';

abstract class DailyGoalsState extends Equatable {
  const DailyGoalsState();

  @override
  List<Object?> get props => const [];
}

class DailyGoalsInitial extends DailyGoalsState {
  const DailyGoalsInitial();
}

class DailyGoalsLoading extends DailyGoalsState {
  const DailyGoalsLoading();
}

class DailyGoalsLoaded extends DailyGoalsState {
  const DailyGoalsLoaded({
    required this.allGoals,
    required this.selectedDate,
    this.horizon = TaskHorizon.daily,
    this.statusFilter = 'All',
  });

  final List<DailyGoalEntity> allGoals;
  final DateTime selectedDate;
  final TaskHorizon horizon;
  final String statusFilter;

  /// Goals scoped to the currently active horizon (Daily/Weekly/Monthly/Quarterly/Half-Yearly/Yearly).
  List<DailyGoalEntity> get horizonGoals {
    return allGoals.where((g) {
      switch (horizon) {
        case TaskHorizon.daily:
          return DateFormatters.isSameDay(g.targetDate, selectedDate);
        case TaskHorizon.weekly:
          final start = DateFormatters.startOfWeek(selectedDate);
          final end = start.add(const Duration(days: 7));
          final d = DateTime(g.targetDate.year, g.targetDate.month, g.targetDate.day);
          return !d.isBefore(start) && d.isBefore(end);
        case TaskHorizon.monthly:
          return g.targetDate.year == selectedDate.year &&
              g.targetDate.month == selectedDate.month;
        case TaskHorizon.quarterly:
          final q = ((selectedDate.month - 1) ~/ 3) + 1;
          final gq = ((g.targetDate.month - 1) ~/ 3) + 1;
          return g.targetDate.year == selectedDate.year && gq == q;
        case TaskHorizon.halfYearly:
          final h = selectedDate.month <= 6 ? 1 : 2;
          final gh = g.targetDate.month <= 6 ? 1 : 2;
          return g.targetDate.year == selectedDate.year && gh == h;
        case TaskHorizon.yearly:
          return g.targetDate.year == selectedDate.year;
      }
    }).toList();
  }

  /// Horizon goals further filtered by status/priority chip.
  List<DailyGoalEntity> get filteredGoals {
    final base = horizonGoals;
    switch (statusFilter) {
      case 'Completed':
        return base.where((g) => g.isCompleted).toList();
      case 'Pending':
        return base.where((g) => !g.isCompleted && !g.isOverdue).toList();
      case 'Overdue':
        return base.where((g) => g.isOverdue).toList();
      case 'High':
      case 'High Priority':
        return base.where((g) => g.priority == 'High').toList();
      case 'Medium':
        return base.where((g) => g.priority == 'Medium').toList();
      case 'Low':
        return base.where((g) => g.priority == 'Low').toList();
      case 'All':
      default:
        return base;
    }
  }

  int get totalCount => horizonGoals.length;
  int get completedCount => horizonGoals.where((g) => g.isCompleted).length;
  int get overdueCount => horizonGoals.where((g) => g.isOverdue).length;
  int get pendingCount =>
      horizonGoals.where((g) => !g.isCompleted && !g.isOverdue).length;

  double get completionPercentage =>
      totalCount == 0 ? 0.0 : (completedCount / totalCount) * 100.0;

  int get totalStreak =>
      allGoals.fold<int>(0, (sum, g) => sum + g.streakCount);

  DailyGoalsLoaded copyWith({
    List<DailyGoalEntity>? allGoals,
    DateTime? selectedDate,
    TaskHorizon? horizon,
    String? statusFilter,
  }) {
    return DailyGoalsLoaded(
      allGoals: allGoals ?? this.allGoals,
      selectedDate: selectedDate ?? this.selectedDate,
      horizon: horizon ?? this.horizon,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  @override
  List<Object?> get props => [allGoals, selectedDate, horizon, statusFilter];
}

class DailyGoalsError extends DailyGoalsState {
  const DailyGoalsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
