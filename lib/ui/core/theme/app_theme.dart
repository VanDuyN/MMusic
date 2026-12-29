import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';

/// The one theme of the app. It is dark whatever the phone is set to.
final appTheme = ThemeData(
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: AppColors.background,
  textTheme: ThemeData.fallback().textTheme.apply(
    bodyColor: AppColors.text,
    displayColor: AppColors.text,
  ),
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
  useMaterial3: false,
);
