import 'package:flutter/material.dart';

/// Responsive utility class for handling different screen sizes
/// Supports mobile devices with various screen sizes
class ResponsiveUtils {
  final BuildContext context;

  ResponsiveUtils(this.context);

  /// Get screen width
  double get screenWidth => MediaQuery.of(context).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(context).size.height;

  /// Get safe area padding
  EdgeInsets get safeAreaPadding => MediaQuery.of(context).padding;

  /// Device breakpoints
  static const double smallMobile = 320; // iPhone SE, small devices
  static const double mediumMobile = 375; // iPhone 12/13/14
  static const double largeMobile = 414; // iPhone Plus, large devices
  static const double extraLargeMobile = 480; // Very large phones

  /// Check if device is small (< 375)
  bool get isSmallMobile => screenWidth < mediumMobile;

  /// Check if device is medium (375-414)
  bool get isMediumMobile =>
      screenWidth >= mediumMobile && screenWidth < largeMobile;

  /// Check if device is large (414-480)
  bool get isLargeMobile =>
      screenWidth >= largeMobile && screenWidth < extraLargeMobile;

  /// Check if device is extra large (>= 480)
  bool get isExtraLargeMobile => screenWidth >= extraLargeMobile;

  /// Responsive width based on design width (default: 375)
  double width(double size, {double designWidth = 375}) {
    return (size / designWidth) * screenWidth;
  }

  /// Responsive height based on design height (default: 812)
  double height(double size, {double designHeight = 812}) {
    return (size / designHeight) * screenHeight;
  }

  /// Responsive font size
  double fontSize(double size) {
    // Scale factor based on screen width
    double scaleFactor = screenWidth / 375;

    // Limit scale factor between 0.85 and 1.2
    scaleFactor = scaleFactor.clamp(0.85, 1.2);

    return size * scaleFactor;
  }

  /// Responsive padding
  EdgeInsets padding({
    double? all,
    double? horizontal,
    double? vertical,
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) {
    return EdgeInsets.only(
      left: width(left ?? horizontal ?? all ?? 0),
      right: width(right ?? horizontal ?? all ?? 0),
      top: height(top ?? vertical ?? all ?? 0),
      bottom: height(bottom ?? vertical ?? all ?? 0),
    );
  }

  /// Responsive margin
  EdgeInsets margin({
    double? all,
    double? horizontal,
    double? vertical,
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) {
    return padding(
      all: all,
      horizontal: horizontal,
      vertical: vertical,
      left: left,
      right: right,
      top: top,
      bottom: bottom,
    );
  }

  /// Responsive border radius
  BorderRadius borderRadius(double radius) {
    return BorderRadius.circular(width(radius));
  }

  /// Responsive icon size
  double iconSize(double size) {
    double scaleFactor = screenWidth / 375;
    scaleFactor = scaleFactor.clamp(0.9, 1.15);
    return size * scaleFactor;
  }

  /// Get responsive value based on device size
  T responsiveValue<T>({required T small, T? medium, T? large, T? extraLarge}) {
    if (isSmallMobile) return small;
    if (isMediumMobile) return medium ?? small;
    if (isLargeMobile) return large ?? medium ?? small;
    return extraLarge ?? large ?? medium ?? small;
  }

  /// Get spacing based on screen size
  double get spacing4 => width(4);
  double get spacing8 => width(8);
  double get spacing12 => width(12);
  double get spacing16 => width(16);
  double get spacing20 => width(20);
  double get spacing24 => width(24);
  double get spacing32 => width(32);

  /// Common widget sizes
  double get avatarSizeSmall => width(32);
  double get avatarSizeMedium => width(40);
  double get avatarSizeLarge => width(48);

  double get buttonHeight => height(48);
  double get inputHeight => height(50);

  /// App bar height (responsive)
  double get appBarHeight =>
      responsiveValue(small: 56.0, medium: 56.0, large: 60.0);

  /// Bottom navigation bar height (responsive)
  double get bottomNavBarHeight =>
      responsiveValue(small: 56.0, medium: 60.0, large: 65.0);

  /// Card elevation
  double get cardElevation =>
      responsiveValue(small: 1.0, medium: 2.0, large: 2.0);

  /// Get text theme with responsive sizes
  TextStyle textStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? height,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontSize: this.fontSize(fontSize),
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: decoration,
    );
  }
}

/// Extension for easy access to ResponsiveUtils
extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);
}

/// Pre-defined responsive text styles
class ResponsiveTextStyles {
  final ResponsiveUtils responsive;

  ResponsiveTextStyles(this.responsive);

  TextStyle get headline1 =>
      responsive.textStyle(fontSize: 32, fontWeight: FontWeight.bold);

  TextStyle get headline2 =>
      responsive.textStyle(fontSize: 24, fontWeight: FontWeight.bold);

  TextStyle get headline3 =>
      responsive.textStyle(fontSize: 20, fontWeight: FontWeight.bold);

  TextStyle get bodyLarge =>
      responsive.textStyle(fontSize: 16, fontWeight: FontWeight.normal);

  TextStyle get bodyMedium =>
      responsive.textStyle(fontSize: 15, fontWeight: FontWeight.normal);

  TextStyle get bodySmall =>
      responsive.textStyle(fontSize: 14, fontWeight: FontWeight.normal);

  TextStyle get caption =>
      responsive.textStyle(fontSize: 12, fontWeight: FontWeight.normal);

  TextStyle get button =>
      responsive.textStyle(fontSize: 15, fontWeight: FontWeight.w600);
}
