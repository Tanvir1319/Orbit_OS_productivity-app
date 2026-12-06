import 'package:flutter/material.dart';

/// Centralized color tokens extracted from the LifeOS / Orbit UI design system.
abstract final class AppColors {
  // Brand & Primary Accent (Teal)
  static const Color primary = Color(0xFF0F8B8D);
  static const Color primaryDark = Color(0xFF0B6E70);
  static const Color primaryLight = Color(0xFF14B8A6);
  static const Color primarySoftTint = Color(0xFFE7F4F3);
  static const Color primaryBorderTint = Color(0xFFB5DFDD);

  // Light Mode Surfaces
  static const Color backgroundLight = Color(0xFFF7F9F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFF9FAFB);
  static const Color borderLight = Color(0xFFE6ECEA);
  static const Color dividerLight = Color(0xFFE5E7EB);

  // Light Mode Typography
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textMutedLight = Color(0xFF9CA3AF);

  // Dark Mode Surfaces
  static const Color backgroundDark = Color(0xFF0F1414);
  static const Color surfaceDark = Color(0xFF161D1D);
  static const Color surfaceSubtleDark = Color(0xFF1E2727);
  static const Color borderDark = Color(0xFF283434);
  static const Color dividerDark = Color(0xFF2C3A3A);

  // Dark Mode Typography
  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textMutedDark = Color(0xFF6B7280);

  // Semantic & Priority Colors
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFDBEAFE);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleSoft = Color(0xFFEDE9FE);

  static Color priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return error;
      case 'medium':
        return warning;
      case 'low':
      default:
        return success;
    }
  }

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'on track':
        return success;
      case 'overdue':
        return error;
      case 'at risk':
        return warning;
      case 'in progress':
      case 'pending':
      default:
        return info;
    }
  }
}
