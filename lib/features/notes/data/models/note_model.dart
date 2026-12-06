import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/note_entity.dart';

part 'note_model.g.dart';

@HiveType(typeId: HiveBoxes.noteTypeId)
class NoteModel extends HiveObject {
  NoteModel({
    required this.id,
    required this.folderId,
    required this.title,
    required this.content,
    this.tags = const [],
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String folderId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String content;

  @HiveField(4)
  final List<String> tags;

  @HiveField(5)
  final bool isFavorite;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime updatedAt;

  factory NoteModel.fromEntity(NoteEntity e) => NoteModel(
        id: e.id,
        folderId: e.folderId,
        title: e.title,
        content: e.content,
        tags: List<String>.from(e.tags),
        isFavorite: e.isFavorite,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
      );

  NoteEntity toEntity() => NoteEntity(
        id: id,
        folderId: folderId,
        title: title,
        content: content,
        tags: List<String>.from(tags),
        isFavorite: isFavorite,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'folderId': folderId,
        'title': title,
        'content': content,
        'tags': tags,
        'isFavorite': isFavorite,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        folderId: json['folderId'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        isFavorite: json['isFavorite'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
