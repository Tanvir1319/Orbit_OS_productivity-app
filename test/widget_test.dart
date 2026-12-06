import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbit/core/navigation/navigation_cubit.dart';
import 'package:orbit/core/responsive/responsive_breakpoints.dart';

void main() {
  test('ResponsiveBreakpoints returns expected design sizes', () {
    expect(
      ResponsiveBreakpoints.designSizeForWidth(390),
      const Size(375, 812),
    );
    expect(
      ResponsiveBreakpoints.designSizeForWidth(800),
      const Size(768, 1024),
    );
    expect(
      ResponsiveBreakpoints.designSizeForWidth(1440),
      const Size(1440, 900),
    );
  });

  test('NavigationCubit updates tab index and sidebar state', () {
    final cubit = NavigationCubit();
    expect(cubit.state.currentIndex, 0);
    expect(cubit.state.isSidebarExpanded, isTrue);

    cubit.setTab(2);
    expect(cubit.state.currentIndex, 2);

    cubit.toggleSidebar();
    expect(cubit.state.isSidebarExpanded, isFalse);

    cubit.close();
  });
}
