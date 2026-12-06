import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../constants/nav_items.dart';
import '../../localization/app_strings.dart';

/// Collapsible Desktop & Web left sidebar matching the LifeOS / Orbit design.
class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    super.key,
    required this.currentIndex,
    required this.isExpanded,
    required this.onSelectTab,
    required this.onToggleExpand,
  });

  final int currentIndex;
  final bool isExpanded;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final border = theme.dividerColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: isExpanded
          ? AppSpacing.sidebarExpandedWidth
          : AppSpacing.sidebarCollapsedWidth,
      decoration: BoxDecoration(
        color: surface,
        border: Border(right: BorderSide(color: border)),
      ),
      child: Column(
        children: [
          // Brand Header
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isExpanded ? 16 : 12,
              vertical: 18,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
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
                if (isExpanded) ...[
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Orbit',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Personal Life OS',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Collapse sidebar',
                    onPressed: onToggleExpand,
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  ),
                ],
              ],
            ),
          ),
          if (!isExpanded)
            IconButton(
              tooltip: 'Expand sidebar',
              onPressed: onToggleExpand,
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
            ),
          const Divider(),
          const SizedBox(height: 12),

          // Navigation Items
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: NavItems.destinations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = NavItems.destinations[index];
                final isSelected = index == currentIndex;
                return _SidebarNavTile(
                  item: item,
                  displayLabel: AppStrings.navLabel(context, item),
                  isSelected: isSelected,
                  isExpanded: isExpanded,
                  onTap: () => onSelectTab(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
    required this.item,
    required this.displayLabel,
    required this.isSelected,
    required this.isExpanded,
    required this.onTap,
  });

  final NavDestinationItem item;
  final String displayLabel;
  final bool isSelected;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = widget.isSelected
        ? (isDark
            ? AppColors.primary.withValues(alpha: 0.2)
            : AppColors.primarySoftTint)
        : _hovered
            ? (isDark
                ? AppColors.surfaceSubtleDark
                : AppColors.surfaceSubtleLight)
            : Colors.transparent;

    final fgColor = widget.isSelected
        ? (isDark ? AppColors.primaryLight : AppColors.primary)
        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Tooltip(
        message: widget.isExpanded ? '' : widget.item.label,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: EdgeInsets.symmetric(
              horizontal: widget.isExpanded ? 12 : 0,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              mainAxisAlignment: widget.isExpanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                if (widget.isSelected && widget.isExpanded)
                  Container(
                    width: 3,
                    height: 18,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                Icon(
                  widget.isSelected
                      ? widget.item.activeIcon
                      : widget.item.icon,
                  size: 20,
                  color: fgColor,
                ),
                if (widget.isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.displayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: widget.isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
