import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../responsive/responsive_extensions.dart';

/// Standardized page wrapper enforcing consistent headers, safe-area padding,
/// and adaptive primary action placement across Mobile, Tablet, and Desktop/Web.
class BaseFeatureScaffold extends StatelessWidget {
  const BaseFeatureScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
    this.headerExtras = const [],
    this.mobileActions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final List<Widget> headerExtras;
  final List<Widget> mobileActions;

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;

    if (isMobile) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.clampedSp(18, min: 17, max: 20),
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
            ],
          ),
          actions: mobileActions,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: theme.dividerColor),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: context.pagePadding,
            child: body,
          ),
        ),
        floatingActionButton: onPrimaryAction != null
            ? FloatingActionButton.extended(
                onPressed: onPrimaryAction,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                icon: Icon(primaryActionIcon ?? Icons.add_rounded),
                label: Text(primaryActionLabel ?? 'Add'),
              )
            : null,
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: context.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Desktop / Tablet Standardized Header Bar
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: context.clampedSp(24, min: 22, max: 28),
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ...headerExtras,
                  if (onPrimaryAction != null) ...[
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: onPrimaryAction,
                      icon: Icon(primaryActionIcon ?? Icons.add_rounded, size: 18),
                      label: Text(primaryActionLabel ?? 'Add'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
