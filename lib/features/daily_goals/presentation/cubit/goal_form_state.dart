import 'package:equatable/equatable.dart';

class GoalFormState extends Equatable {
  const GoalFormState({
    this.title = '',
    this.description = '',
    this.priority = 'High',
    required this.startDate,
    required this.dueDate,
    this.scheduledTime,
    this.category = 'Personal',
    this.planningPeriod = 'Today',
    this.subtasks = const [],
  });

  final String title;
  final String description;
  final String priority;
  final DateTime startDate;
  final DateTime dueDate;
  final String? scheduledTime;
  final String category;
  final String planningPeriod;
  final List<String> subtasks;

  bool get isValid => title.trim().isNotEmpty;

  GoalFormState copyWith({
    String? title,
    String? description,
    String? priority,
    DateTime? startDate,
    DateTime? dueDate,
    String? scheduledTime,
    bool clearScheduledTime = false,
    String? category,
    String? planningPeriod,
    List<String>? subtasks,
  }) {
    return GoalFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      scheduledTime:
          clearScheduledTime ? null : (scheduledTime ?? this.scheduledTime),
      category: category ?? this.category,
      planningPeriod: planningPeriod ?? this.planningPeriod,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  @override
  List<Object?> get props => [
        title,
        description,
        priority,
        startDate,
        dueDate,
        scheduledTime,
        category,
        planningPeriod,
        subtasks,
      ];
}
