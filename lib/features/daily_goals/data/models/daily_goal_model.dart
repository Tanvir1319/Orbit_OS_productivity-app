import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/daily_goal_entity.dart';

part 'daily_goal_model.g.dart';

@HiveType(typeId: HiveBoxes.dailyGoalTypeId)
class DailyGoalModel extends HiveObject {
  DailyGoalModel({
    required this.id,
    required this.title,
    this.description,
    required this.isCompleted,
    required this.targetDate,
    required this.streakCount,
    required this.priority,
    this.startDate,
    this.scheduledTime,
    this.category = 'Personal',
    this.planningPeriod = 'Today',
    this.subtasks = const [],
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final bool isCompleted;

  @HiveField(4)
  final DateTime targetDate;

  @HiveField(5)
  final int streakCount;

  @HiveField(6)
  final String priority;

  @HiveField(7)
  final DateTime? startDate;

  @HiveField(8)
  final String? scheduledTime;

  @HiveField(9)
  final String category;

  @HiveField(10)
  final String planningPeriod;

  @HiveField(11)
  final List<String> subtasks;

  factory DailyGoalModel.fromEntity(DailyGoalEntity entity) {
    return DailyGoalModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isCompleted: entity.isCompleted,
      targetDate: entity.targetDate,
      streakCount: entity.streakCount,
      priority: entity.priority,
      startDate: entity.startDate,
      scheduledTime: entity.scheduledTime,
      category: entity.category,
      planningPeriod: entity.planningPeriod,
      subtasks: List<String>.from(entity.subtasks),
    );
  }

  DailyGoalEntity toEntity() {
    return DailyGoalEntity(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      targetDate: targetDate,
      streakCount: streakCount,
      priority: priority,
      startDate: startDate,
      scheduledTime: scheduledTime,
      category: category,
      planningPeriod: planningPeriod,
      subtasks: List<String>.from(subtasks),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'targetDate': targetDate.toIso8601String(),
      'streakCount': streakCount,
      'priority': priority,
      'startDate': startDate?.toIso8601String(),
      'scheduledTime': scheduledTime,
      'category': category,
      'planningPeriod': planningPeriod,
      'subtasks': subtasks,
    };
  }

  factory DailyGoalModel.fromJson(Map<String, dynamic> json) {
    return DailyGoalModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      targetDate: DateTime.parse(json['targetDate'] as String),
      streakCount: json['streakCount'] as int? ?? 0,
      priority: json['priority'] as String? ?? 'Medium',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      scheduledTime: json['scheduledTime'] as String?,
      category: json['category'] as String? ?? 'Personal',
      planningPeriod: json['planningPeriod'] as String? ?? 'Today',
      subtasks: (json['subtasks'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
