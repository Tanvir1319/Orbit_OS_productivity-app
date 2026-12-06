import 'package:equatable/equatable.dart';

import '../../domain/entities/daily_goal_entity.dart';

enum TaskHorizon {
  daily('Daily', 'Today'),
  weekly('Weekly', 'This Week'),
  monthly('Monthly', 'This Month'),
  quarterly('Quarterly', 'This Quarter'),
  halfYearly('Half-Yearly', 'Half-Yearly'),
  yearly('Yearly', 'Yearly');

  const TaskHorizon(this.label, this.defaultPlanningPeriod);
  final String label;
  final String defaultPlanningPeriod;
}

abstract class DailyGoalsEvent extends Equatable {
  const DailyGoalsEvent();

  @override
  List<Object?> get props => const [];
}

class LoadGoalsEvent extends DailyGoalsEvent {
  const LoadGoalsEvent({this.initialHorizon});

  final TaskHorizon? initialHorizon;

  @override
  List<Object?> get props => [initialHorizon];
}

class AddGoalEvent extends DailyGoalsEvent {
  const AddGoalEvent(this.goal);

  final DailyGoalEntity goal;

  @override
  List<Object?> get props => [goal];
}

class ToggleGoalCompletionEvent extends DailyGoalsEvent {
  const ToggleGoalCompletionEvent(this.goalId);

  final String goalId;

  @override
  List<Object?> get props => [goalId];
}

class DeleteGoalEvent extends DailyGoalsEvent {
  const DeleteGoalEvent(this.goalId);

  final String goalId;

  @override
  List<Object?> get props => [goalId];
}

class FilterGoalsByDateEvent extends DailyGoalsEvent {
  const FilterGoalsByDateEvent(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

class ChangeTaskHorizonEvent extends DailyGoalsEvent {
  const ChangeTaskHorizonEvent(this.horizon);

  final TaskHorizon horizon;

  @override
  List<Object?> get props => [horizon];
}

class ChangeStatusFilterEvent extends DailyGoalsEvent {
  const ChangeStatusFilterEvent(this.filter);

  final String filter; // All, Completed, Pending, Overdue, High, Medium, Low

  @override
  List<Object?> get props => [filter];
}
