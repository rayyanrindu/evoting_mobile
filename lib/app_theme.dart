import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const Color desktopPageBackground = Color(0xFFE9ECEF);
  static const Color webPageBackground = Color(0xFFE9ECEF);

  static Color get pageBackground =>
      kIsWeb ? webPageBackground : desktopPageBackground;
}
