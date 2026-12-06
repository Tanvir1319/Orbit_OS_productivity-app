import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity representing a task/goal across Daily, Weekly,
/// Monthly, Quarterly, Half-Yearly, and Yearly planning horizons.
class DailyGoalEntity extends Equatable {
  const DailyGoalEntity({
    required this.id,
    required this.title,
    this.description,
    required this.isCompleted,
    required this.targetDate,
    this.streakCount = 0,
    this.priority = 'Medium',
    this.startDate,
    this.scheduledTime,
    this.category = 'Personal',
    this.planningPeriod = 'Today',
    this.subtasks = const [],
  });

  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime targetDate;
  final int streakCount;
  final String priority; // High, Medium, Low
  final DateTime? startDate;
  final String? scheduledTime;
  final String category; // Wellness, Health, Planning, Work, Personal, Growth, Finance
  final String planningPeriod; // Today, This Week, This Month, This Quarter, Half-Yearly, Yearly
  final List<String> subtasks;

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return due.isBefore(today);
  }

  String get computedStatus {
    if (isCompleted) return 'Completed';
    if (isOverdue) return 'Overdue';
    return 'Pending';
  }

  DailyGoalEntity copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? targetDate,
    int? streakCount,
    String? priority,
    DateTime? startDate,
    String? scheduledTime,
    String? category,
    String? planningPeriod,
    List<String>? subtasks,
  }) {
    return DailyGoalEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      targetDate: targetDate ?? this.targetDate,
      streakCount: streakCount ?? this.streakCount,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      category: category ?? this.category,
      planningPeriod: planningPeriod ?? this.planningPeriod,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isCompleted,
        targetDate,
        streakCount,
        priority,
        startDate,
        scheduledTime,
        category,
        planningPeriod,
        subtasks,
      ];
}
