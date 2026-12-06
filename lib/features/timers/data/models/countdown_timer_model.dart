import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/countdown_timer_entity.dart';

part 'countdown_timer_model.g.dart';

@HiveType(typeId: HiveBoxes.timerTypeId)
class CountdownTimerModel extends HiveObject {
  CountdownTimerModel({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.iconName = 'timer',
    this.colorValue = 0xFF0F8B8D,
    required this.updatedAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime startDate;

  @HiveField(3)
  final DateTime endDate;

  @HiveField(4)
  final String iconName;

  @HiveField(5)
  final int colorValue;

  @HiveField(6)
  final DateTime updatedAt;

  factory CountdownTimerModel.fromEntity(CountdownTimerEntity e) =>
      CountdownTimerModel(
        id: e.id,
        title: e.title,
        startDate: e.startDate,
        endDate: e.endDate,
        iconName: e.iconName,
        colorValue: e.colorValue,
        updatedAt: e.updatedAt,
      );

  CountdownTimerEntity toEntity() => CountdownTimerEntity(
        id: id,
        title: title,
        startDate: startDate,
        endDate: endDate,
        iconName: iconName,
        colorValue: colorValue,
        updatedAt: updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'iconName': iconName,
        'colorValue': colorValue,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CountdownTimerModel.fromJson(Map<String, dynamic> json) =>
      CountdownTimerModel(
        id: json['id'] as String,
        title: json['title'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        iconName: json['iconName'] as String? ?? 'timer',
        colorValue: json['colorValue'] as int? ?? 0xFF0F8B8D,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
