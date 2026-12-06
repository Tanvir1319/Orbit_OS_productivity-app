import 'package:flutter_bloc/flutter_bloc.dart';

import 'navigation_state.dart';

/// Manages active tab index and Desktop/Web collapsible sidebar state.
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const NavigationState());

  void setTab(int index) {
    if (index == state.currentIndex) return;
    emit(state.copyWith(currentIndex: index));
  }

  void toggleSidebar() {
    emit(state.copyWith(isSidebarExpanded: !state.isSidebarExpanded));
  }

  void setSidebarExpanded(bool expanded) {
    if (expanded == state.isSidebarExpanded) return;
    emit(state.copyWith(isSidebarExpanded: expanded));
  }
}
