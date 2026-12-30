import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';

/// The one theme of the app. It is dark whatever the phone is set to.
final appTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: AppColors.background,
  textTheme: ThemeData.dark(useMaterial3: false).textTheme
      .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.dark,
    error: AppColors.error,
  ),
  // Raised above the black screens, like the bottom sheets.
  dialogTheme: const DialogThemeData(backgroundColor: AppColors.darkGray),
  useMaterial3: false,
);
