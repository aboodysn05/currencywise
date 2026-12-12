import 'package:material_ui/material_ui.dart';

import 'constants.dart';

ThemeData buildAppTheme() {
  const buttonSize = Size.square(AppSizes.touchTarget);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    appBarTheme: AppBarTheme(
      toolbarHeight: AppSizes.appBarHeight,
      titleSpacing: AppSizes.smallGap,
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.transparent,
      titleTextStyle: AppTextStyles.title.copyWith(fontFamily: 'Inter'),
      centerTitle: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.fabRadius),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: StadiumBorder(),
      side: BorderSide(color: AppColors.border),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryContainer,
      labelStyle: AppTextStyles.label,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    inputDecorationTheme: _inputTheme,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.border),
        minimumSize: buttonSize,
      ),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      primaryContainer: AppColors.primaryContainer,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.secondaryText,
      error: AppColors.overBudget,
    ),
    scaffoldBackgroundColor: AppColors.background,
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: AppSizes.cardElevation,
      shadowColor: AppColors.shadow,
      surfaceTintColor: AppColors.transparent,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: buttonSize),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: buttonSize),
    ),
  );
}

const _fieldBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(AppSizes.compactRadius)),
  borderSide: BorderSide(color: AppColors.border),
);

const _inputTheme = InputDecorationTheme(
  constraints: BoxConstraints(minHeight: AppSizes.fieldHeight),
  filled: true,
  fillColor: AppColors.surface,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  contentPadding: EdgeInsets.all(AppSizes.iconGap),
  border: _fieldBorder,
  enabledBorder: _fieldBorder,
  errorMaxLines: 3,
);
