import 'package:flutter/material.dart';

/// Multi-platform responsive breakpoints and dynamic ScreenUtil design sizes.
abstract final class ResponsiveBreakpoints {
  static const double mobileMaxWidth = 600.0;
  static const double tabletMaxWidth = 1024.0;

  static const Size mobileDesignSize = Size(375, 812);
  static const Size tabletDesignSize = Size(768, 1024);
  static const Size desktopDesignSize = Size(1440, 900);

  static Size designSizeForWidth(double width) {
    if (width < mobileMaxWidth) return mobileDesignSize;
    if (width <= tabletMaxWidth) return tabletDesignSize;
    return desktopDesignSize;
  }
}
