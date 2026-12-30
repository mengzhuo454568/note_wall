import 'package:flutter/material.dart';

/// 设计文档第 4 章的色彩 Token。
class AppColors {
  static const bgLight = Color(0xFFF5F6F8);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const ink = Color(0xFF171A1F);
  static const ink2 = Color(0xFF5A6070);
  static const ink3 = Color(0xFF98A0AE);
  static const line = Color(0xFFE8EAF0);
  static const accent = Color(0xFF3B62F6);
  static const accentSoft = Color(0xFFE8EDFF);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFFE9EB);
  static const tag = Color(0xFF5B6472);

  static const bgDark = Color(0xFF0F1115);
  static const surfaceDark = Color(0xFF171A20);
  static const inkDark = Color(0xFFF2F4F8);
  static const ink2Dark = Color(0xFFB9C0CC);
  static const lineDark = Color(0xFF262B33);

  /// 六种便签纸颜色（浅色）。
  static const noteLight = <Color>[
    Color(0xFFFFF2C2),
    Color(0xFFD9F0E4),
    Color(0xFFDBE9FF),
    Color(0xFFFFE1E8),
    Color(0xFFE9E2FF),
    Color(0xFFECEEF3),
  ];

  /// 深色下降低饱和度与亮度。
  static const noteDark = <Color>[
    Color(0xFF4A4226),
    Color(0xFF24382F),
    Color(0xFF202E44),
    Color(0xFF442832),
    Color(0xFF312B44),
    Color(0xFF2A2D33),
  ];

  static Color noteColor(int index, bool dark) {
    final list = dark ? noteDark : noteLight;
    if (index < 0 || index >= list.length) return list[0];
    return list[index];
  }
}

class AppTheme {
  static ThemeData light() => _build(false);
  static ThemeData dark() => _build(true);

  static ThemeData _build(bool dark) {
    final bg = dark ? AppColors.bgDark : AppColors.bgLight;
    final surface = dark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final ink2 = dark ? AppColors.ink2Dark : AppColors.ink2;
    final line = dark ? AppColors.lineDark : AppColors.line;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: AppColors.accent,
      surface: surface,
      onSurface: ink,
      outline: line,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: TextStyle(
          fontSize: 26,
          height: 32 / 26,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 21,
          height: 28 / 21,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        titleSmall: TextStyle(
          fontSize: 14.5,
          height: 20 / 14.5,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 15, height: 1.6, color: ink),
        bodyMedium: TextStyle(fontSize: 15, height: 1.6, color: ink),
        bodySmall: TextStyle(
          fontSize: 12.5,
          height: 18 / 12.5,
          color: ink2,
        ),
        labelSmall: TextStyle(
          fontSize: 10.5,
          height: 14 / 10.5,
          fontWeight: FontWeight.w500,
          color: AppColors.tag,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: dark ? AppColors.ink2Dark : AppColors.ink3),
        border: border(line),
        enabledBorder: border(line),
        focusedBorder: border(AppColors.accent, 2),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2A2F38) : AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
