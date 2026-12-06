import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/notice_entity.dart';

part 'notice_model.g.dart';

@HiveType(typeId: HiveBoxes.noticeTypeId)
class NoticeModel extends HiveObject {
  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.expiresAt,
    this.isPinned = false,
    this.isDone = false,
    this.attachmentNames = const [],
    this.attachmentPaths = const [],
    required this.createdAt,
    this.colorValue = 0xFF0F8B8D,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final String priority;

  @HiveField(5)
  final DateTime expiresAt;

  @HiveField(6)
  final bool isPinned;

  @HiveField(7)
  final bool isDone;

  @HiveField(8)
  final List<String> attachmentNames;

  @HiveField(9)
  final List<String> attachmentPaths;

  @HiveField(10)
  final DateTime createdAt;

  @HiveField(11)
  final int colorValue;

  factory NoticeModel.fromEntity(NoticeEntity e) => NoticeModel(
        id: e.id,
        title: e.title,
        description: e.description,
        category: e.category,
        priority: e.priority,
        expiresAt: e.expiresAt,
        isPinned: e.isPinned,
        isDone: e.isDone,
        attachmentNames: List<String>.from(e.attachmentNames),
        attachmentPaths: List<String>.from(e.attachmentPaths),
        createdAt: e.createdAt,
        colorValue: e.colorValue,
      );

  NoticeEntity toEntity() => NoticeEntity(
        id: id,
        title: title,
        description: description,
        category: category,
        priority: priority,
        expiresAt: expiresAt,
        isPinned: isPinned,
        isDone: isDone,
        attachmentNames: List<String>.from(attachmentNames),
        attachmentPaths: List<String>.from(attachmentPaths),
        createdAt: createdAt,
        colorValue: colorValue,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'expiresAt': expiresAt.toIso8601String(),
        'isPinned': isPinned,
        'isDone': isDone,
        'attachmentNames': attachmentNames,
        'attachmentPaths': attachmentPaths,
        'createdAt': createdAt.toIso8601String(),
        'colorValue': colorValue,
      };

  factory NoticeModel.fromJson(Map<String, dynamic> json) => NoticeModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'General',
        priority: json['priority'] as String? ?? 'Medium',
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        isPinned: json['isPinned'] as bool? ?? false,
        isDone: json['isDone'] as bool? ?? false,
        attachmentNames: (json['attachmentNames'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        attachmentPaths: (json['attachmentPaths'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        colorValue: json['colorValue'] as int? ?? 0xFF0F8B8D,
      );
}
