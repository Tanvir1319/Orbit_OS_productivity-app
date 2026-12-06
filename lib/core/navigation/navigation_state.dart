import 'package:equatable/equatable.dart';

/// Immutable state for the unified multi-platform navigation shell.
class NavigationState extends Equatable {
  const NavigationState({
    this.currentIndex = 0,
    this.isSidebarExpanded = true,
  });

  final int currentIndex;
  final bool isSidebarExpanded;

  NavigationState copyWith({
    int? currentIndex,
    bool? isSidebarExpanded,
  }) {
    return NavigationState(
      currentIndex: currentIndex ?? this.currentIndex,
      isSidebarExpanded: isSidebarExpanded ?? this.isSidebarExpanded,
    );
  }

  @override
  List<Object?> get props => [currentIndex, isSidebarExpanded];
}
