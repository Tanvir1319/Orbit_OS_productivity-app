import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'responsive_breakpoints.dart';

/// Responsive BuildContext extensions powered by MediaQuery.sizeOf(context)
/// and clamped flutter_screenutil scaling.
extension ResponsiveContextX on BuildContext {
  Size get viewportSize => MediaQuery.sizeOf(this);

  double get screenWidth => viewportSize.width;
  double get screenHeight => viewportSize.height;

  bool get isMobile => screenWidth < ResponsiveBreakpoints.mobileMaxWidth;

  bool get isTablet =>
      screenWidth >= ResponsiveBreakpoints.mobileMaxWidth &&
      screenWidth <= ResponsiveBreakpoints.tabletMaxWidth;

  bool get isDesktop => screenWidth > ResponsiveBreakpoints.tabletMaxWidth;

  /// Clamps scaled font sizes so desktop/ultrawide viewports never over-scale.
  double clampedSp(double base, {double? min, double? max}) {
    final scaled = base.sp;
    final lower = min ?? base * 0.9;
    final upper = max ?? base * 1.15;
    return scaled.clamp(lower, upper).toDouble();
  }

  /// Clamps horizontal spacing so containers stay well-proportioned across sizes.
  double clampedW(double base, {double? min, double? max}) {
    final scaled = base.w;
    final lower = min ?? base * 0.85;
    final upper = max ?? base * 1.25;
    return scaled.clamp(lower, upper).toDouble();
  }

  EdgeInsets get pagePadding {
    if (isMobile) return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    if (isTablet) return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    return const EdgeInsets.symmetric(horizontal: 28, vertical: 20);
  }
}
