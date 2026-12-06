import 'package:equatable/equatable.dart';

import '../../domain/entities/notice_entity.dart';

abstract class NoticesState extends Equatable {
  const NoticesState();

  @override
  List<Object?> get props => const [];
}

class NoticesInitial extends NoticesState {
  const NoticesInitial();
}

class NoticesLoading extends NoticesState {
  const NoticesLoading();
}

class NoticesLoaded extends NoticesState {
  const NoticesLoaded({
    required this.notices,
    this.filter = 'Active',
    this.searchQuery = '',
    this.notificationMessage,
  });

  final List<NoticeEntity> notices;
  final String filter;
  final String searchQuery;
  final String? notificationMessage;

  List<NoticeEntity> get filteredNotices {
    final q = searchQuery.trim().toLowerCase();
    return notices.where((n) {
      final matchesFilter = switch (filter) {
        'Active' => n.isActive,
        'Upcoming' => n.isUpcoming,
        'Expired' => n.isExpired,
        'Pinned' => n.isPinned,
        _ => true,
      };
      final matchesSearch = q.isEmpty ||
          n.title.toLowerCase().contains(q) ||
          n.description.toLowerCase().contains(q) ||
          n.category.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  NoticesLoaded copyWith({
    List<NoticeEntity>? notices,
    String? filter,
    String? searchQuery,
    String? notificationMessage,
    bool clearNotification = false,
  }) {
    return NoticesLoaded(
      notices: notices ?? this.notices,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      notificationMessage: clearNotification
          ? null
          : (notificationMessage ?? this.notificationMessage),
    );
  }

  @override
  List<Object?> get props => [
        notices,
        filter,
        searchQuery,
        notificationMessage,
      ];
}

class NoticesError extends NoticesState {
  const NoticesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
