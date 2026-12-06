import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity for a Date Countdown Timer.
class CountdownTimerEntity extends Equatable {
  const CountdownTimerEntity({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.iconName = 'timer',
    this.colorValue = 0xFF0F8B8D,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final String iconName;
  final int colorValue;
  final DateTime updatedAt;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get daysRemaining {
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(_today).inDays;
    return diff < 0 ? 0 : diff;
  }

  String get status {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    if (_today.isBefore(start)) return 'Upcoming';
    if (!_today.isBefore(end)) return 'Completed';
    return 'Active';
  }

  double get progressFraction {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final totalDays = end.difference(start).inDays;
    if (totalDays <= 0) return status == 'Completed' ? 1.0 : 0.0;
    final elapsed = _today.difference(start).inDays;
    return (elapsed / totalDays).clamp(0.0, 1.0);
  }

  int get progressPercent => (progressFraction * 100).round();

  @override
  List<Object?> get props => [
        id,
        title,
        startDate,
        endDate,
        iconName,
        colorValue,
        updatedAt,
      ];
}
