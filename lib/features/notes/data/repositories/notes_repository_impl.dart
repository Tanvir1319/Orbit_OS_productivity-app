import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/note_attachment_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/note_folder_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_datasource.dart';
import '../models/note_folder_model.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  const NotesRepositoryImpl(this._localDataSource);

  final NotesLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<NoteFolderEntity>>> getFolders() async {
    try {
      final list = await _localDataSource.getFolders();
      return Right(list.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, NoteFolderEntity>> createFolder(
    NoteFolderEntity folder,
  ) async {
    try {
      final saved = await _localDataSource.saveFolder(
        NoteFolderModel.fromEntity(folder),
      );
      return Right(saved.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteFolder(String folderId) async {
    try {
      await _localDataSource.deleteFolder(folderId);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getNotes() async {
    try {
      final list = await _localDataSource.getNotes();
      return Right(list.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, NoteEntity>> saveNote(NoteEntity note) async {
    try {
      final saved = await _localDataSource.saveNote(NoteModel.fromEntity(note));
      return Right(saved.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteNote(String noteId) async {
    try {
      await _localDataSource.deleteNote(noteId);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<NoteAttachmentEntity>>> getAttachments() async {
    try {
      final list = await _localDataSource.getAttachments();
      return Right(list.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, NoteAttachmentEntity?>> pickAndSaveLocalAttachment({
    required String folderId,
    String? noteId,
  }) async {
    try {
      final saved = await _localDataSource.pickAndSaveLocalAttachment(
        folderId: folderId,
        noteId: noteId,
      );
      return Right(saved?.toEntity());
    } on FileStorageException catch (e) {
      return Left(FileStorageFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAttachment(String attachmentId) async {
    try {
      await _localDataSource.deleteAttachment(attachmentId);
      return const Right(unit);
    } on FileStorageException catch (e) {
      return Left(FileStorageFailure(e.message));
    }
  }
}
