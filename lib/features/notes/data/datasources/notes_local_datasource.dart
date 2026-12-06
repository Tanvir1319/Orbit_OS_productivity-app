import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/error/exceptions.dart';
import '../models/note_attachment_model.dart';
import '../models/note_folder_model.dart';
import '../models/note_model.dart';

abstract interface class NotesLocalDataSource {
  Future<List<NoteFolderModel>> getFolders();
  Future<NoteFolderModel> saveFolder(NoteFolderModel folder);
  Future<void> deleteFolder(String folderId);

  Future<List<NoteModel>> getNotes();
  Future<NoteModel> saveNote(NoteModel note);
  Future<void> deleteNote(String noteId);

  Future<List<NoteAttachmentModel>> getAttachments();
  Future<NoteAttachmentModel?> pickAndSaveLocalAttachment({
    required String folderId,
    String? noteId,
  });
  Future<void> deleteAttachment(String attachmentId);
}

class NotesLocalDataSourceImpl implements NotesLocalDataSource {
  NotesLocalDataSourceImpl({
    required Box<NoteFolderModel> foldersBox,
    required Box<NoteModel> notesBox,
    required Box<NoteAttachmentModel> attachmentsBox,
  })  : _foldersBox = foldersBox,
        _notesBox = notesBox,
        _attachmentsBox = attachmentsBox;

  final Box<NoteFolderModel> _foldersBox;
  final Box<NoteModel> _notesBox;
  final Box<NoteAttachmentModel> _attachmentsBox;

  factory NotesLocalDataSourceImpl.fromHive() {
    return NotesLocalDataSourceImpl(
      foldersBox: Hive.box<NoteFolderModel>(HiveBoxes.noteFoldersBox),
      notesBox: Hive.box<NoteModel>(HiveBoxes.notesBox),
      attachmentsBox:
          Hive.box<NoteAttachmentModel>(HiveBoxes.noteAttachmentsBox),
    );
  }

  @override
  Future<List<NoteFolderModel>> getFolders() async {
    try {
      if (_foldersBox.isEmpty) {
        final now = DateTime.now();
        final defaults = [
          NoteFolderModel(id: 'work', name: 'Work', createdAt: now),
          NoteFolderModel(id: 'personal', name: 'Personal', createdAt: now),
          NoteFolderModel(id: 'ideas', name: 'Ideas', createdAt: now),
          NoteFolderModel(id: 'research', name: 'Research', createdAt: now),
        ];
        for (final f in defaults) {
          await _foldersBox.put(f.id, f);
        }
      }
      return _foldersBox.values.toList();
    } catch (e) {
      throw CacheException('Failed to read folders: $e');
    }
  }

  @override
  Future<NoteFolderModel> saveFolder(NoteFolderModel folder) async {
    try {
      await _foldersBox.put(folder.id, folder);
      return folder;
    } catch (e) {
      throw CacheException('Failed to save folder: $e');
    }
  }

  @override
  Future<void> deleteFolder(String folderId) async {
    try {
      await _foldersBox.delete(folderId);
    } catch (e) {
      throw CacheException('Failed to delete folder: $e');
    }
  }

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      final list = _notesBox.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (e) {
      throw CacheException('Failed to read notes: $e');
    }
  }

  @override
  Future<NoteModel> saveNote(NoteModel note) async {
    try {
      await _notesBox.put(note.id, note);
      return note;
    } catch (e) {
      throw CacheException('Failed to save note: $e');
    }
  }

  @override
  Future<void> deleteNote(String noteId) async {
    try {
      await _notesBox.delete(noteId);
    } catch (e) {
      throw CacheException('Failed to delete note: $e');
    }
  }

  @override
  Future<List<NoteAttachmentModel>> getAttachments() async {
    try {
      final list = _attachmentsBox.values.toList()
        ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
      return list;
    } catch (e) {
      throw CacheException('Failed to read attachments: $e');
    }
  }

  @override
  Future<NoteAttachmentModel?> pickAndSaveLocalAttachment({
    required String folderId,
    String? noteId,
  }) async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (files.isEmpty) return null;

      final picked = files.first;
      final id = const Uuid().v4();
      final ext = (picked.extension ?? 'file').toLowerCase();
      String savedPath = picked.path ?? picked.name;

      int fileSizeBytes = 0;

      // Copy file locally inside the machine's persistent app documents folder
      if (!kIsWeb && picked.path != null) {
        final docsDir = await getApplicationDocumentsDirectory();
        final targetDir = Directory(
          '${docsDir.path}${Platform.pathSeparator}orbit_attachments${Platform.pathSeparator}$folderId',
        );
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        final destFile = File(
          '${targetDir.path}${Platform.pathSeparator}${id}_${picked.name}',
        );
        await File(picked.path!).copy(destFile.path);
        savedPath = destFile.path;
        fileSizeBytes = await destFile.length();
      }

      final model = NoteAttachmentModel(
        id: id,
        folderId: folderId,
        noteId: noteId,
        fileName: picked.name,
        fileExtension: ext,
        localFilePath: savedPath,
        fileSizeBytes: fileSizeBytes,
        addedAt: DateTime.now(),
      );
      await _attachmentsBox.put(model.id, model);
      return model;
    } catch (e) {
      throw FileStorageException('Failed to save local attachment: $e');
    }
  }

  @override
  Future<void> deleteAttachment(String attachmentId) async {
    try {
      final existing = _attachmentsBox.get(attachmentId);
      if (existing != null && !kIsWeb) {
        final file = File(existing.localFilePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
      await _attachmentsBox.delete(attachmentId);
    } catch (e) {
      throw FileStorageException('Failed to delete attachment: $e');
    }
  }
}
