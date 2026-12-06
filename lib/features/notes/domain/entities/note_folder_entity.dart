import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity for a Note Folder (supports nested subfolders).
class NoteFolderEntity extends Equatable {
  const NoteFolderEntity({
    required this.id,
    required this.name,
    this.parentFolderId,
    required this.createdAt,
    this.colorValue = 0xFF0F8B8D,
    this.iconName = 'folder',
  });

  final String id;
  final String name;
  final String? parentFolderId;
  final DateTime createdAt;
  final int colorValue;
  final String iconName;

  @override
  List<Object?> get props =>
      [id, name, parentFolderId, createdAt, colorValue, iconName];
}
