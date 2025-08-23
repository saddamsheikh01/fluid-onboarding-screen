import 'package:flutter/material.dart';

class AppConstants {
  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Fluid animation constants
  static const double baseScale = 1.2;
  static const double scaleVariation = 0.05;
  static const double offsetVariation = 20.0;
  static const double animationDuration = 2000.0;
  
  // Swipe constants
  static const double swipeThreshold = 20.0;
  static const double swipeCompletionRatio = 0.8;
  static const double minSwipeWidth = 0.5;
  
  // UI constants
  static const double topPadding = 75.0;
  static const double bottomPadding = 25.0;
  static const double horizontalPadding = 20.0;
  static const double contentHorizontalPadding = 18.0;
  static const double sliderHeight = 14.0;
  static const double assetSize = 70.0;
  static const int rotationRadius = 300;
  
  // Colors
  static const Color redAltColor = Color(0xFF8F1818);
  static const Color yellowAltColor = Color(0xFF904E93);
  static const Color blueAltColor = Color(0xFFFFB138);
  
  // Text styles
  static const TextStyle titleStyle = TextStyle(
    height: 1.2,
    fontSize: 30.0,
    fontFamily: 'MarcellusSC',
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w300,
    fontFamily: 'Lexend',
    color: Colors.white,
  );
}
