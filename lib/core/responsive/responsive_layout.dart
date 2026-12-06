import 'package:flutter/material.dart';

import 'responsive_extensions.dart';

/// Adaptive layout widget switching cleanly between Mobile, Tablet, and Desktop.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder desktop;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop) {
      return desktop(context);
    }
    if (context.isTablet) {
      return (tablet ?? desktop)(context);
    }
    return mobile(context);
  }
}
