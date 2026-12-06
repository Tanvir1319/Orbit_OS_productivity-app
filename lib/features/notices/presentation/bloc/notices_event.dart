import 'package:equatable/equatable.dart';

import '../../domain/entities/notice_entity.dart';

abstract class NoticesEvent extends Equatable {
  const NoticesEvent();

  @override
  List<Object?> get props => const [];
}

class LoadNoticesEvent extends NoticesEvent {
  const LoadNoticesEvent();
}

class AddNoticeEvent extends NoticesEvent {
  const AddNoticeEvent(this.notice);

  final NoticeEntity notice;

  @override
  List<Object?> get props => [notice];
}

class TogglePinNoticeEvent extends NoticesEvent {
  const TogglePinNoticeEvent(this.notice);

  final NoticeEntity notice;

  @override
  List<Object?> get props => [notice];
}

class MarkNoticeDoneEvent extends NoticesEvent {
  const MarkNoticeDoneEvent(this.notice);

  final NoticeEntity notice;

  @override
  List<Object?> get props => [notice];
}

class DeleteNoticeEvent extends NoticesEvent {
  const DeleteNoticeEvent(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class FilterNoticesEvent extends NoticesEvent {
  const FilterNoticesEvent(this.filter);

  final String filter; // Active, Upcoming, Expired, Pinned

  @override
  List<Object?> get props => [filter];
}

class SearchNoticesEvent extends NoticesEvent {
  const SearchNoticesEvent(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
