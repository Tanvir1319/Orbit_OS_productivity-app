import 'package:equatable/equatable.dart';

import '../../domain/entities/note_attachment_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/note_folder_entity.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => const [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  const NotesLoaded({
    required this.folders,
    required this.notes,
    required this.attachments,
    this.selectedFolderId,
    this.searchQuery = '',
  });

  final List<NoteFolderEntity> folders;
  final List<NoteEntity> notes;
  final List<NoteAttachmentEntity> attachments;
  final String? selectedFolderId;
  final String searchQuery;

  List<NoteEntity> get visibleNotes {
    return notes.where((n) {
      final matchesFolder =
          selectedFolderId == null || n.folderId == selectedFolderId;
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.tags.any((t) => t.toLowerCase().contains(q));
      return matchesFolder && matchesQuery;
    }).toList();
  }

  List<NoteAttachmentEntity> get visibleAttachments {
    if (selectedFolderId == null) return attachments;
    return attachments.where((a) => a.folderId == selectedFolderId).toList();
  }

  String folderNameFor(String folderId) {
    for (final f in folders) {
      if (f.id == folderId) return f.name;
    }
    return 'General';
  }

  int countForFolder(String folderId) {
    return notes.where((n) => n.folderId == folderId).length +
        attachments.where((a) => a.folderId == folderId).length;
  }

  NotesLoaded copyWith({
    List<NoteFolderEntity>? folders,
    List<NoteEntity>? notes,
    List<NoteAttachmentEntity>? attachments,
    String? selectedFolderId,
    bool clearSelectedFolder = false,
    String? searchQuery,
  }) {
    return NotesLoaded(
      folders: folders ?? this.folders,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      selectedFolderId: clearSelectedFolder
          ? null
          : (selectedFolderId ?? this.selectedFolderId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props =>
      [folders, notes, attachments, selectedFolderId, searchQuery];
}

class NotesError extends NotesState {
  const NotesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
