import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/about_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/expense_list_screen.dart';
import 'screens/expense_details_screen.dart';
import 'state/app_state.dart';
import 'utils/constants.dart';

void main() {
  runApp(const CurrencyWiseApp());
}

class CurrencyWiseApp extends StatefulWidget {
  const CurrencyWiseApp({super.key});

  @override
  State<CurrencyWiseApp> createState() => _CurrencyWiseAppState();
}

class _CurrencyWiseAppState extends State<CurrencyWiseApp> {
  final appState = AppState();

  @override
  void dispose() {
    appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CurrencyWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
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
          elevation: AppSizes.flatElevation,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            minimumSize: const Size.square(AppSizes.touchTarget),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => DashboardScreen(appState: appState),
        '/converter': (context) => ConverterScreen(appState: appState),
        '/settings': (context) => SettingsScreen(appState: appState),
        '/about': (context) => AboutScreen(appState: appState),
        '/add': (context) => AddExpenseScreen(appState: appState),
        '/expenses': (context) => ExpenseListScreen(appState: appState),
        '/details': (context) => ExpenseDetailsScreen(
          homeCurrency: appState.userProfile.homeCurrency,
        ),
      },
    );
  }
}
