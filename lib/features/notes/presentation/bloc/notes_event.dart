import 'package:equatable/equatable.dart';

import '../../domain/entities/note_entity.dart';
import '../../domain/entities/note_folder_entity.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => const [];
}

class LoadNotesWorkspaceEvent extends NotesEvent {
  const LoadNotesWorkspaceEvent();
}

class CreateFolderEvent extends NotesEvent {
  const CreateFolderEvent(this.folder);

  final NoteFolderEntity folder;

  @override
  List<Object?> get props => [folder];
}

class DeleteFolderEvent extends NotesEvent {
  const DeleteFolderEvent(this.folderId);

  final String folderId;

  @override
  List<Object?> get props => [folderId];
}

class SelectFolderEvent extends NotesEvent {
  const SelectFolderEvent(this.folderId);

  final String? folderId; // null = All Notes

  @override
  List<Object?> get props => [folderId];
}

class SaveNoteEvent extends NotesEvent {
  const SaveNoteEvent(this.note);

  final NoteEntity note;

  @override
  List<Object?> get props => [note];
}

class DeleteNoteEvent extends NotesEvent {
  const DeleteNoteEvent(this.noteId);

  final String noteId;

  @override
  List<Object?> get props => [noteId];
}

class ToggleFavoriteNoteEvent extends NotesEvent {
  const ToggleFavoriteNoteEvent(this.note);

  final NoteEntity note;

  @override
  List<Object?> get props => [note];
}

class SearchNotesEvent extends NotesEvent {
  const SearchNotesEvent(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class PickLocalAttachmentEvent extends NotesEvent {
  const PickLocalAttachmentEvent({
    required this.folderId,
    this.noteId,
  });

  final String folderId;
  final String? noteId;

  @override
  List<Object?> get props => [folderId, noteId];
}

class DeleteAttachmentEvent extends NotesEvent {
  const DeleteAttachmentEvent(this.attachmentId);

  final String attachmentId;

  @override
  List<Object?> get props => [attachmentId];
}
