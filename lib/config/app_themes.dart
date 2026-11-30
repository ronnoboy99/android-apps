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
import 'package:google_fonts/google_fonts.dart';
import 'package:mindful/config/app_colors.dart';
import 'package:mindful/ui/transitions/default_page_transition_builder.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppTheme {
  /// Used only when the user picks a custom accent color from settings.
  /// The default Mindful look uses [AppColors.blue] instead of a seed color.
  static const _kSeedColor = Colors.indigo;

  static final _kShimmerEffect = ShimmerEffect(
    highlightColor: Colors.white.withValues(alpha: 0.6),
    baseColor: Colors.grey.withValues(alpha: 0.3),
  );

  /// Custom transition for page routes
  static const _kPageTransitionTheme = PageTransitionsTheme(
    builders: {TargetPlatform.android: DefaultPageTransitionsBuilder()},
  );

  static final materialColors = <String, MaterialColor>{
    'Amber': Colors.amber,
    'Blue': Colors.blue,
    'Blue Grey': Colors.blueGrey,
    'Brown': Colors.brown,
    'Cyan': Colors.cyan,
    'Deep Orange': Colors.deepOrange,
    'Deep Purple': Colors.deepPurple,
    'Green': Colors.green,
    'Grey': Colors.grey,
    'Indigo': Colors.indigo,
    'Light Blue': Colors.lightBlue,
    'Light Green': Colors.lightGreen,
    'Lime': Colors.lime,
    'Orange': Colors.orange,
    'Pink': Colors.pink,
    'Purple': Colors.purple,
    'Red': Colors.red,
    'Teal': Colors.teal,
    'Yellow': Colors.yellow,
  };

  static ThemeData darkTheme({Color? seedColor, required bool isAmoled}) {
    final accent = seedColor ?? AppColors.blue;

    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor ?? _kSeedColor,
      brightness: Brightness.dark,
      surface: isAmoled ? Colors.black : const Color(0xFF101418),
    ).copyWith(
      primary: accent,
      secondaryContainer: AppColors.cardFillDark,
      onSecondaryContainer: Colors.white,
      surfaceContainer: AppColors.cardFillDark,
      surfaceContainerHigh: isAmoled ? Colors.black : const Color(0xFF101418),
      surfaceContainerLow: AppColors.cardFillDark,
      onSurfaceVariant: const Color(0xFF9CA7B5),
      outline: const Color(0xFF4B5563),
    );

    return _buildTheme(scheme, isAmoled: isAmoled);
  }

  static ThemeData lightTheme({Color? seedColor}) {
    final accent = seedColor ?? AppColors.blue;

    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor ?? _kSeedColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: accent,
      onPrimary: Colors.white,
      secondaryContainer: AppColors.cardFillLight,
      onSecondaryContainer: AppColors.ink,
      surface: Colors.white,
      onSurface: AppColors.ink,
      surfaceContainer: AppColors.cardFillLight,
      surfaceContainerHigh: Colors.white,
      surfaceContainerLow: AppColors.cardFillLight,
      onSurfaceVariant: AppColors.slate,
      outline: AppColors.slate,
    );

    return _buildTheme(scheme, isAmoled: false);
  }

  /// Shared theme construction so light/dark stay visually consistent.
  static ThemeData _buildTheme(ColorScheme scheme, {required bool isAmoled}) {
    final isDark = scheme.brightness == Brightness.dark;
    final baseTextTheme =
        ThemeData(brightness: scheme.brightness, useMaterial3: true)
            .textTheme;
    final interTextTheme = GoogleFonts.interTextTheme(baseTextTheme).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return ThemeData.from(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: interTextTheme,
    ).copyWith(
      scaffoldBackgroundColor: isAmoled ? Colors.black : scheme.surface,
      pageTransitionsTheme: _kPageTransitionTheme,
      extensions: [
        isDark
            ? SkeletonizerConfigData.dark(effect: _kShimmerEffect)
            : SkeletonizerConfigData(effect: _kShimmerEffect),
      ],

      /// Pill-shaped bottom navigation, text labels always visible, the
      /// selected item is bold ink/white and unselected ones are muted.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),

      /// Solid ink/white pill buttons for primary calls-to-action
      /// (Emergency pause, Save group, Start bedtime, etc).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.onSurface,
          foregroundColor: scheme.surface,
          minimumSize: const Size.fromHeight(56),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          shape: const StadiumBorder(),
        ),
      ),

      /// Clean minimal switches: blue track when on, no outline.
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
      ),

      /// Pill-shaped text fields with a plain outline, matching the
      /// "Add a website" / "Group name" inputs in the mockups.
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),

      /// Pill chips for tab-style selectors (Apps / Websites, etc).
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: scheme.onSurface,
        labelStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
        secondaryLabelStyle: TextStyle(
            color: scheme.surface, fontSize: 13, fontWeight: FontWeight.w500),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide.none,
        ),
      ),
    );
  }
}
