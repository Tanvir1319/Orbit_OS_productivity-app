import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity for a Notice / Announcement with expiry tracking,
/// pinning, completion notification, and local machine file attachments.
class NoticeEntity extends Equatable {
  const NoticeEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.expiresAt,
    this.isPinned = false,
    this.isDone = false,
    this.attachmentNames = const [],
    this.attachmentPaths = const [],
    required this.createdAt,
    this.colorValue = 0xFF0F8B8D,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String priority; // High, Medium, Low
  final DateTime expiresAt;
  final bool isPinned;
  final bool isDone;
  final List<String> attachmentNames;
  final List<String> attachmentPaths;
  final DateTime createdAt;
  final int colorValue;

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiresAt.year, expiresAt.month, expiresAt.day);
    return exp.difference(today).inDays;
  }

  bool get isExpired => daysRemaining < 0 || isDone;
  bool get isUpcoming => !isDone && daysRemaining > 7;
  bool get isActive => !isDone && daysRemaining >= 0;

  NoticeEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? priority,
    DateTime? expiresAt,
    bool? isPinned,
    bool? isDone,
    List<String>? attachmentNames,
    List<String>? attachmentPaths,
    DateTime? createdAt,
    int? colorValue,
  }) {
    return NoticeEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      expiresAt: expiresAt ?? this.expiresAt,
      isPinned: isPinned ?? this.isPinned,
      isDone: isDone ?? this.isDone,
      attachmentNames: attachmentNames ?? this.attachmentNames,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
      createdAt: createdAt ?? this.createdAt,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        priority,
        expiresAt,
        isPinned,
        isDone,
        attachmentNames,
        attachmentPaths,
        createdAt,
        colorValue,
      ];
}
