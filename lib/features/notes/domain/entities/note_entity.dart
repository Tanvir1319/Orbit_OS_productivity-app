import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity for a Note stored inside a folder.
class NoteEntity extends Equatable {
  const NoteEntity({
    required this.id,
    required this.folderId,
    required this.title,
    required this.content,
    this.tags = const [],
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String folderId;
  final String title;
  final String content;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteEntity copyWith({
    String? id,
    String? folderId,
    String? title,
    String? content,
    List<String>? tags,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteEntity(
      id: id ?? this.id,
      folderId: folderId ?? this.folderId,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        folderId,
        title,
        content,
        tags,
        isFavorite,
        createdAt,
        updatedAt,
      ];
}
