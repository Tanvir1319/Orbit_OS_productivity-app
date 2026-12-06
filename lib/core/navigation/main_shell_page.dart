import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/nav_items.dart';
import '../localization/app_strings.dart';
import '../responsive/responsive_layout.dart';
import 'navigation_cubit.dart';
import 'navigation_state.dart';
import 'widgets/desktop_sidebar.dart';

/// Unified multi-platform responsive shell wrapping GoRouter's StatefulNavigationShell.
class MainShellPage extends StatelessWidget {
  const MainShellPage({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(BuildContext context, int index) {
    context.read<NavigationCubit>().setTab(index);
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = navigationShell.currentIndex;
    final theme = Theme.of(context);

    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, navState) {
        return ResponsiveLayout(
          // Mobile (< 600px): Scrollable Bottom Tab Bar for all separate tabs
          mobile: (context) => Scaffold(
            body: navigationShell,
            bottomNavigationBar: Container(
              height: 66,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.dividerColor),
                ),
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                itemCount: NavItems.destinations.length,
                itemBuilder: (context, i) {
                  final d = NavItems.destinations[i];
                  final selected = i == activeIndex;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _onDestinationSelected(context, i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primarySoftTint
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? d.activeIcon : d.icon,
                            size: 20,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondaryLight,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.navLabel(context, d),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Tablet (600px - 1024px): Scrollable NavigationRail + Divider + Content
          tablet: (context) => Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.sizeOf(context).height - 24,
                      ),
                      child: IntrinsicHeight(
                        child: NavigationRail(
                          selectedIndex: activeIndex,
                          onDestinationSelected: (i) =>
                              _onDestinationSelected(context, i),
                          labelType: NavigationRailLabelType.all,
                          indicatorColor: AppColors.primarySoftTint,
                          leading: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.hub_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          destinations: NavItems.destinations
                              .map(
                                (d) => NavigationRailDestination(
                                  icon: Icon(d.icon),
                                  selectedIcon: Icon(
                                    d.activeIcon,
                                    color: AppColors.primary,
                                  ),
                                  label: Text(AppStrings.navLabel(context, d)),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ),

          // Desktop & Web (> 1024px): Collapsible Sidebar + Max-Width Constrained Content
          desktop: (context) => Scaffold(
            body: Row(
              children: [
                DesktopSidebar(
                  currentIndex: activeIndex,
                  isExpanded: navState.isSidebarExpanded,
                  onSelectTab: (i) => _onDestinationSelected(context, i),
                  onToggleExpand: () =>
                      context.read<NavigationCubit>().toggleSidebar(),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.maxContentWidth,
                      ),
                      child: navigationShell,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
