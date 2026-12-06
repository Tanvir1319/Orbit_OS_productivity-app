import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';

part 'resource_models.g.dart';

@HiveType(typeId: HiveBoxes.resourceFolderTypeId)
class ResourceFolderModel extends HiveObject {
  ResourceFolderModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.updatedAt,
    this.iconName = 'folder',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int colorValue;

  @HiveField(3)
  final DateTime updatedAt;

  @HiveField(4)
  final String iconName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'updatedAt': updatedAt.toIso8601String(),
        'iconName': iconName,
      };

  factory ResourceFolderModel.fromJson(Map<String, dynamic> json) =>
      ResourceFolderModel(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: json['colorValue'] as int? ?? 0xFF0F8B8D,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        iconName: json['iconName'] as String? ?? 'folder',
      );
}

@HiveType(typeId: HiveBoxes.resourceItemTypeId)
class ResourceItemModel extends HiveObject {
  ResourceItemModel({
    required this.id,
    required this.folderId,
    required this.fileName,
    required this.fileExtension,
    required this.localFilePath,
    required this.fileSizeBytes,
    this.isFavorite = false,
    required this.addedAt,
    this.description,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String folderId;

  @HiveField(2)
  final String fileName;

  @HiveField(3)
  final String fileExtension;

  @HiveField(4)
  final String localFilePath;

  @HiveField(5)
  final int fileSizeBytes;

  @HiveField(6)
  final bool isFavorite;

  @HiveField(7)
  final DateTime addedAt;

  @HiveField(8)
  final String? description;

  ResourceItemModel copyWith({bool? isFavorite}) => ResourceItemModel(
        id: id,
        folderId: folderId,
        fileName: fileName,
        fileExtension: fileExtension,
        localFilePath: localFilePath,
        fileSizeBytes: fileSizeBytes,
        isFavorite: isFavorite ?? this.isFavorite,
        addedAt: addedAt,
        description: description,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'folderId': folderId,
        'fileName': fileName,
        'fileExtension': fileExtension,
        'localFilePath': localFilePath,
        'fileSizeBytes': fileSizeBytes,
        'isFavorite': isFavorite,
        'addedAt': addedAt.toIso8601String(),
        'description': description,
      };

  factory ResourceItemModel.fromJson(Map<String, dynamic> json) =>
      ResourceItemModel(
        id: json['id'] as String,
        folderId: json['folderId'] as String,
        fileName: json['fileName'] as String,
        fileExtension: json['fileExtension'] as String,
        localFilePath: json['localFilePath'] as String,
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
        isFavorite: json['isFavorite'] as bool? ?? false,
        addedAt: DateTime.parse(json['addedAt'] as String),
        description: json['description'] as String?,
      );
}
