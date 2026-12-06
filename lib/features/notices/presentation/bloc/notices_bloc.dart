import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/notices_repository.dart';
import 'notices_event.dart';
import 'notices_state.dart';

class NoticesBloc extends Bloc<NoticesEvent, NoticesState> {
  NoticesBloc(this._repository) : super(const NoticesInitial()) {
    on<LoadNoticesEvent>(_onLoad);
    on<AddNoticeEvent>(_onAdd);
    on<TogglePinNoticeEvent>(_onTogglePin);
    on<MarkNoticeDoneEvent>(_onMarkDone);
    on<DeleteNoticeEvent>(_onDelete);
    on<FilterNoticesEvent>(_onFilter);
    on<SearchNoticesEvent>(_onSearch);
  }

  final NoticesRepository _repository;

  Future<void> _onLoad(
    LoadNoticesEvent event,
    Emitter<NoticesState> emit,
  ) async {
    final current = state;
    if (current is! NoticesLoaded) {
      emit(const NoticesLoading());
    }
    final res = await _repository.getNotices();
    res.fold(
      (f) => emit(NoticesError(f.message)),
      (notices) => emit(
        NoticesLoaded(
          notices: notices,
          filter: current is NoticesLoaded ? current.filter : 'Active',
          searchQuery: current is NoticesLoaded ? current.searchQuery : '',
        ),
      ),
    );
  }

  Future<void> _onAdd(
    AddNoticeEvent event,
    Emitter<NoticesState> emit,
  ) async {
    final res = await _repository.saveNotice(event.notice);
    res.fold(
      (f) => emit(NoticesError(f.message)),
      (_) => add(const LoadNoticesEvent()),
    );
  }

  Future<void> _onTogglePin(
    TogglePinNoticeEvent event,
    Emitter<NoticesState> emit,
  ) async {
    final updated = event.notice.copyWith(isPinned: !event.notice.isPinned);
    final res = await _repository.saveNotice(updated);
    res.fold(
      (f) => emit(NoticesError(f.message)),
      (_) => add(const LoadNoticesEvent()),
    );
  }

  Future<void> _onMarkDone(
    MarkNoticeDoneEvent event,
    Emitter<NoticesState> emit,
  ) async {
    final nextDone = !event.notice.isDone;
    final updated = event.notice.copyWith(isDone: nextDone);
    final res = await _repository.saveNotice(updated);
    await res.fold(
      (f) async => emit(NoticesError(f.message)),
      (_) async {
        final listRes = await _repository.getNotices();
        final current = state;
        listRes.fold(
          (f) => emit(NoticesError(f.message)),
          (notices) => emit(
            NoticesLoaded(
              notices: notices,
              filter: current is NoticesLoaded ? current.filter : 'Active',
              searchQuery: current is NoticesLoaded ? current.searchQuery : '',
              notificationMessage: nextDone
                  ? 'Notice completed: "${event.notice.title}"'
                  : 'Notice reopened: "${event.notice.title}"',
            ),
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteNoticeEvent event,
    Emitter<NoticesState> emit,
  ) async {
    final res = await _repository.deleteNotice(event.id);
    res.fold(
      (f) => emit(NoticesError(f.message)),
      (_) => add(const LoadNoticesEvent()),
    );
  }

  void _onFilter(FilterNoticesEvent event, Emitter<NoticesState> emit) {
    final current = state;
    if (current is NoticesLoaded) {
      emit(current.copyWith(filter: event.filter, clearNotification: true));
    }
  }

  void _onSearch(SearchNoticesEvent event, Emitter<NoticesState> emit) {
    final current = state;
    if (current is NoticesLoaded) {
      emit(
        current.copyWith(searchQuery: event.query, clearNotification: true),
      );
    }
  }
}
