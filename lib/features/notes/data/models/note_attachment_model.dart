import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../domain/entities/note_attachment_entity.dart';

part 'note_attachment_model.g.dart';

@HiveType(typeId: HiveBoxes.noteAttachmentTypeId)
class NoteAttachmentModel extends HiveObject {
  NoteAttachmentModel({
    required this.id,
    required this.folderId,
    this.noteId,
    required this.fileName,
    required this.fileExtension,
    required this.localFilePath,
    required this.fileSizeBytes,
    required this.addedAt,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String folderId;

  @HiveField(2)
  final String? noteId;

  @HiveField(3)
  final String fileName;

  @HiveField(4)
  final String fileExtension;

  @HiveField(5)
  final String localFilePath;

  @HiveField(6)
  final int fileSizeBytes;

  @HiveField(7)
  final DateTime addedAt;

  factory NoteAttachmentModel.fromEntity(NoteAttachmentEntity e) =>
      NoteAttachmentModel(
        id: e.id,
        folderId: e.folderId,
        noteId: e.noteId,
        fileName: e.fileName,
        fileExtension: e.fileExtension,
        localFilePath: e.localFilePath,
        fileSizeBytes: e.fileSizeBytes,
        addedAt: e.addedAt,
      );

  NoteAttachmentEntity toEntity() => NoteAttachmentEntity(
        id: id,
        folderId: folderId,
        noteId: noteId,
        fileName: fileName,
        fileExtension: fileExtension,
        localFilePath: localFilePath,
        fileSizeBytes: fileSizeBytes,
        addedAt: addedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'folderId': folderId,
        'noteId': noteId,
        'fileName': fileName,
        'fileExtension': fileExtension,
        'localFilePath': localFilePath,
        'fileSizeBytes': fileSizeBytes,
        'addedAt': addedAt.toIso8601String(),
      };

  factory NoteAttachmentModel.fromJson(Map<String, dynamic> json) =>
      NoteAttachmentModel(
        id: json['id'] as String,
        folderId: json['folderId'] as String,
        noteId: json['noteId'] as String?,
        fileName: json['fileName'] as String,
        fileExtension: json['fileExtension'] as String,
        localFilePath: json['localFilePath'] as String,
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
        addedAt: DateTime.parse(json['addedAt'] as String),
      );
}
