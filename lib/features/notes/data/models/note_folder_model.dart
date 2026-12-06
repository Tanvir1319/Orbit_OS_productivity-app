import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/note_folder_entity.dart';

part 'note_folder_model.g.dart';

@HiveType(typeId: HiveBoxes.noteFolderTypeId)
class NoteFolderModel extends HiveObject {
  NoteFolderModel({
    required this.id,
    required this.name,
    this.parentFolderId,
    required this.createdAt,
    this.colorValue = 0xFF0F8B8D,
    this.iconName = 'folder',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? parentFolderId;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final int colorValue;

  @HiveField(5)
  final String iconName;

  factory NoteFolderModel.fromEntity(NoteFolderEntity e) => NoteFolderModel(
        id: e.id,
        name: e.name,
        parentFolderId: e.parentFolderId,
        createdAt: e.createdAt,
        colorValue: e.colorValue,
        iconName: e.iconName,
      );

  NoteFolderEntity toEntity() => NoteFolderEntity(
        id: id,
        name: name,
        parentFolderId: parentFolderId,
        createdAt: createdAt,
        colorValue: colorValue,
        iconName: iconName,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parentFolderId': parentFolderId,
        'createdAt': createdAt.toIso8601String(),
        'colorValue': colorValue,
        'iconName': iconName,
      };

  factory NoteFolderModel.fromJson(Map<String, dynamic> json) =>
      NoteFolderModel(
        id: json['id'] as String,
        name: json['name'] as String,
        parentFolderId: json['parentFolderId'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        colorValue: json['colorValue'] as int? ?? 0xFF0F8B8D,
        iconName: json['iconName'] as String? ?? 'folder',
      );
}
