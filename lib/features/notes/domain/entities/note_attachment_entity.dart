import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity for any locally persisted attachment
/// (PPT, DOC, Excel, PDF, Photo, or any file) linked to a folder or note.
class NoteAttachmentEntity extends Equatable {
  const NoteAttachmentEntity({
    required this.id,
    required this.folderId,
    this.noteId,
    required this.fileName,
    required this.fileExtension,
    required this.localFilePath,
    required this.fileSizeBytes,
    required this.addedAt,
  });

  final String id;
  final String folderId;
  final String? noteId;
  final String fileName;
  final String fileExtension;
  final String localFilePath;
  final int fileSizeBytes;
  final DateTime addedAt;

  @override
  List<Object?> get props => [
        id,
        folderId,
        noteId,
        fileName,
        fileExtension,
        localFilePath,
        fileSizeBytes,
        addedAt,
      ];
}
