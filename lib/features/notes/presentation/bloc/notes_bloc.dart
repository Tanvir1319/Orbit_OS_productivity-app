import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/notes_repository.dart';
import 'notes_event.dart';
import 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc(this._repository) : super(const NotesInitial()) {
    on<LoadNotesWorkspaceEvent>(_onLoad);
    on<CreateFolderEvent>(_onCreateFolder);
    on<DeleteFolderEvent>(_onDeleteFolder);
    on<SelectFolderEvent>(_onSelectFolder);
    on<SaveNoteEvent>(_onSaveNote);
    on<DeleteNoteEvent>(_onDeleteNote);
    on<ToggleFavoriteNoteEvent>(_onToggleFavorite);
    on<SearchNotesEvent>(_onSearch);
    on<PickLocalAttachmentEvent>(_onPickAttachment);
    on<DeleteAttachmentEvent>(_onDeleteAttachment);
  }

  final NotesRepository _repository;

  Future<void> _onLoad(
    LoadNotesWorkspaceEvent event,
    Emitter<NotesState> emit,
  ) async {
    final current = state;
    if (current is! NotesLoaded) {
      emit(const NotesLoading());
    }
    final foldersRes = await _repository.getFolders();
    final notesRes = await _repository.getNotes();
    final attachmentsRes = await _repository.getAttachments();

    foldersRes.fold(
      (f) => emit(NotesError(f.message)),
      (folders) => notesRes.fold(
        (f) => emit(NotesError(f.message)),
        (notes) => attachmentsRes.fold(
          (f) => emit(NotesError(f.message)),
          (attachments) => emit(
            NotesLoaded(
              folders: folders,
              notes: notes,
              attachments: attachments,
              selectedFolderId:
                  current is NotesLoaded ? current.selectedFolderId : null,
              searchQuery: current is NotesLoaded ? current.searchQuery : '',
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onCreateFolder(
    CreateFolderEvent event,
    Emitter<NotesState> emit,
  ) async {
    final res = await _repository.createFolder(event.folder);
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }

  Future<void> _onDeleteFolder(
    DeleteFolderEvent event,
    Emitter<NotesState> emit,
  ) async {
    final current = state;
    if (current is NotesLoaded && current.selectedFolderId == event.folderId) {
      emit(current.copyWith(clearSelectedFolder: true));
    }
    final res = await _repository.deleteFolder(event.folderId);
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }

  void _onSelectFolder(SelectFolderEvent event, Emitter<NotesState> emit) {
    final current = state;
    if (current is NotesLoaded) {
      emit(
        current.copyWith(
          selectedFolderId: event.folderId,
          clearSelectedFolder: event.folderId == null,
        ),
      );
    }
  }

  Future<void> _onSaveNote(
    SaveNoteEvent event,
    Emitter<NotesState> emit,
  ) async {
    final res = await _repository.saveNote(event.note);
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }

  Future<void> _onDeleteNote(
    DeleteNoteEvent event,
    Emitter<NotesState> emit,
  ) async {
    final res = await _repository.deleteNote(event.noteId);
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteNoteEvent event,
    Emitter<NotesState> emit,
  ) async {
    final updated = event.note.copyWith(
      isFavorite: !event.note.isFavorite,
      updatedAt: DateTime.now(),
    );
    add(SaveNoteEvent(updated));
  }

  void _onSearch(SearchNotesEvent event, Emitter<NotesState> emit) {
    final current = state;
    if (current is NotesLoaded) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  Future<void> _onPickAttachment(
    PickLocalAttachmentEvent event,
    Emitter<NotesState> emit,
  ) async {
    final res = await _repository.pickAndSaveLocalAttachment(
      folderId: event.folderId,
      noteId: event.noteId,
    );
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }

  Future<void> _onDeleteAttachment(
    DeleteAttachmentEvent event,
    Emitter<NotesState> emit,
  ) async {
    final res = await _repository.deleteAttachment(event.attachmentId);
    res.fold(
      (f) => emit(NotesError(f.message)),
      (_) => add(const LoadNotesWorkspaceEvent()),
    );
  }
}
