import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/note_attachment_entity.dart';
import '../entities/note_entity.dart';
import '../entities/note_folder_entity.dart';

abstract interface class NotesRepository {
  Future<Either<Failure, List<NoteFolderEntity>>> getFolders();
  Future<Either<Failure, NoteFolderEntity>> createFolder(NoteFolderEntity folder);
  Future<Either<Failure, Unit>> deleteFolder(String folderId);

  Future<Either<Failure, List<NoteEntity>>> getNotes();
  Future<Either<Failure, NoteEntity>> saveNote(NoteEntity note);
  Future<Either<Failure, Unit>> deleteNote(String noteId);

  Future<Either<Failure, List<NoteAttachmentEntity>>> getAttachments();
  Future<Either<Failure, NoteAttachmentEntity?>> pickAndSaveLocalAttachment({
    required String folderId,
    String? noteId,
  });
  Future<Either<Failure, Unit>> deleteAttachment(String attachmentId);
}
