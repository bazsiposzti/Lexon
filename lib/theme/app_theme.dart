import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background   = Color(0xFF07070F);
  static const Color surface      = Color(0xFF0F0F1E);
  static const Color surfaceAlt   = Color(0xFF16162A);

  // Borders / inactive
  static const Color borderEmpty  = Color(0xFF2A2A42);
  static const Color borderFilled = Color(0xFF5A5A8A);
  static const Color keyDefault   = Color(0xFF1E1E38);

  // Tile states  – neon palette instead of classic green/yellow/grey
  static const Color correct      = Color(0xFF00E5A8); // teal/cyan
  static const Color present      = Color(0xFFFFAA00); // amber/orange
  static const Color absent       = Color(0xFF252535); // dark muted

  // Glow versions (used for box shadows)
  static const Color correctGlow  = Color(0x6600E5A8);
  static const Color presentGlow  = Color(0x66FFAA00);

  // Keyboard
  static const Color keyCorrect   = Color(0xFF00C48C);
  static const Color keyPresent   = Color(0xFFCC8800); // darker amber
  static const Color keyAbsent    = Color(0xFF1A1A2E);

  // Text
  static const Color textPrimary  = Color(0xFFEAEAFF);
  static const Color textMuted    = Color(0xFF6B6B9B);
  static const Color textOnNeon   = Color(0xFF07070F);

  // Accent for title / UI chrome
  static const Color accent       = Color(0xFF7B5EA7);
  static const Color accentBright = Color(0xFFB57BFF);

  // Message bar colours
  static const Color msgError     = Color(0xFFFF6B35);
  static const Color msgSuccess   = Color(0xFF00E5A8);
  static const Color msgInfo      = Color(0xFFB57BFF);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: true,
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accentBright,
          surface: AppColors.surface,
        ),
      );
}