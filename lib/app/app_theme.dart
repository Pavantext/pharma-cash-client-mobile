import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Material 3 theme built only from the Apothecary tokens (no default purple).
abstract final class AppTheme {
  static ThemeData light() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.inkGreen,
      onPrimary: AppColors.slip,
      primaryContainer: AppColors.inkGreenTint,
      onPrimaryContainer: AppColors.inkGreen,
      secondary: AppColors.seal,
      onSecondary: AppColors.slip,
      secondaryContainer: AppColors.sealTint,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.leaf,
      onTertiary: AppColors.slip,
      error: AppColors.brick,
      onError: AppColors.slip,
      errorContainer: AppColors.brickTint,
      onErrorContainer: AppColors.brick,
      surface: AppColors.slip,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.slip,
      surfaceContainerLow: AppColors.slip,
      surfaceContainer: AppColors.slipSecondary,
      surfaceContainerHigh: AppColors.paperDeep,
      surfaceContainerHighest: AppColors.paperDeep,
      outline: AppColors.fieldBorder,
      outlineVariant: AppColors.border,
      shadow: AppColors.shadow,
      scrim: AppColors.backdrop,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.slip,
      inversePrimary: AppColors.inkGreenTint,
      surfaceTint: Colors.transparent,
    );

    final TextTheme text = TextTheme(
      displaySmall: AppTypography.display(),
      headlineMedium: AppTypography.display(size: 28),
      headlineSmall: AppTypography.display(size: 24),
      titleLarge: AppTypography.display(size: 22),
      titleMedium: AppTypography.body(weight: 620),
      titleSmall: AppTypography.body(size: 15, weight: 620),
      bodyLarge: AppTypography.body(),
      bodyMedium: AppTypography.body(size: 15.5),
      bodySmall: AppTypography.body(size: 13.5, color: AppColors.muted),
      labelLarge: AppTypography.body(size: 16.5, weight: 640),
      labelMedium: AppTypography.body(size: 14, weight: 600),
      labelSmall: AppTypography.mono(size: 11.5),
    );

    const OutlineInputBorder fieldBorder = OutlineInputBorder(
      borderRadius: AppRadius.fieldRadius,
      borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.5),
    );

    final ButtonStyle pill = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 52)),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder()),
      textStyle: WidgetStatePropertyAll<TextStyle>(
        AppTypography.body(size: 16.5, weight: 640),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: 22),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      canvasColor: AppColors.paper,
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.indicFallback,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(
        color: AppColors.rule,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTypography.display(size: 22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.slip,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: AppTypography.body(color: AppColors.placeholder),
        labelStyle: AppTypography.body(weight: 600, color: AppColors.inkSoft),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        helperStyle: AppTypography.body(size: 14, color: AppColors.muted),
        errorStyle: AppTypography.body(
          size: 14,
          weight: 560,
          color: AppColors.brick,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.seal, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.brick, width: 1.5),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.brick, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: pill.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color>(
            (Set<WidgetState> states) => states.contains(WidgetState.disabled)
                ? AppColors.inkGreen.withValues(alpha: 0.38)
                : AppColors.inkGreen,
          ),
          foregroundColor: const WidgetStatePropertyAll<Color>(AppColors.slip),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: pill.copyWith(
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.inkGreen,
          ),
          side: const WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: AppColors.rule, width: 1.5),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: pill.copyWith(
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.inkGreen,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? AppColors.slip
              : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? AppColors.inkGreen
              : AppColors.paperDeep,
        ),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.slip,
        modalBackgroundColor: AppColors.slip,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.rule,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: AppTypography.body(size: 15.5, color: AppColors.slip),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.fieldRadius,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.inkGreen,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.inkGreen,
        selectionColor: AppColors.sealTint,
        selectionHandleColor: AppColors.seal,
      ),
    );
  }
}
