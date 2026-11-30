/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter/material.dart';

/// Central brand palette for the "Mindful" redesign.
///
/// Keeping every hard-coded color used by the new look in one place makes it
/// easy to re-theme later and keeps [AppTheme] readable.
abstract class AppColors {
  /// Primary brand blue, used for the hero gradient, switches and links.
  static const Color blue = Color(0xFF0B6FB8);

  /// Deep navy, the bottom stop of the brand gradient.
  static const Color navy = Color(0xFF042A6B);

  /// Darkest navy, used only for the splash screen's third gradient stop.
  static const Color navyDarkest = Color(0xFF021A4A);

  /// Near-black ink used for primary text and the solid pill buttons.
  static const Color ink = Color(0xFF1C1C1E);

  /// Soft blue-grey used for card surfaces in the light theme.
  static const Color cardFillLight = Color(0xFFF1F5FB);

  /// Matching dark-theme card surface.
  static const Color cardFillDark = Color(0xFF1B2330);

  /// Secondary/subtitle text color (light theme).
  static const Color slate = Color(0xFF6B7280);

  /// Slightly darker secondary text / trailing value color.
  static const Color slateDark = Color(0xFF4B5563);

  /// App-avatar chip background + foreground (initials bubbles).
  static const Color avatarBg = Color(0xFFCFE0F5);
  static const Color avatarFg = Color(0xFF0B3A8C);

  /// Colors of the share-of-screen-time bars, darkest (most used) first.
  static const List<Color> shareBarPalette = [
    Color(0xFF042A6B),
    Color(0xFF0B6FB8),
    Color(0xFF4A9BE0),
    Color(0xFF9CC4EE),
    Color(0xFFD5E4F6),
  ];

  /// The hero gradient used on the splash screen and feature cards.
  static const List<Color> heroGradient = [blue, navy];

  /// The fuller 3-stop gradient used behind the splash screen.
  static const List<Color> splashGradient = [blue, navy, navyDarkest];
}
