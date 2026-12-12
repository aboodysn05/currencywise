import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/about_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/expense_list_screen.dart';
import 'screens/expense_details_screen.dart';
import 'state/app_state.dart';
import 'services/storage_service.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // This initializes Flutter's widget system before asynchronous work begins.
  final state = await AppState.load(StorageService()); // Load the application state from storage using the StorageService.
  runApp(CurrencyWiseApp(appState: state)); // Run the CurrencyWiseApp widget, passing the loaded application state to it.
}

class CurrencyWiseApp extends StatefulWidget {
  const CurrencyWiseApp({super.key, required this.appState});
  final AppState appState;

  @override
  State<CurrencyWiseApp> createState() => _CurrencyWiseAppState();
}

class _CurrencyWiseAppState extends State<CurrencyWiseApp> {
  AppState get appState => widget.appState;

  @override
  void dispose() {
    appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget buildSetup(BuildContext context) => SetupScreen(appState: appState);

    return MaterialApp(
      title: 'CurrencyWise',
      builder: (context, child) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) => Column(
          children: [
            if (appState.storageError != null)
              Material(
                color: AppColors.primaryContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.padding),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        appState.storageError!,
                        style: AppTextStyles.body,
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(child: child!),
          ],
        ),
      ),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        appBarTheme: AppBarTheme(
          toolbarHeight: AppSizes.appBarHeight,
          titleSpacing: AppSizes.smallGap,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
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
        inputDecorationTheme: const InputDecorationTheme(
          constraints: BoxConstraints(minHeight: AppSizes.fieldHeight),
          filled: true,
          fillColor: AppColors.surface,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: EdgeInsets.all(AppSizes.iconGap),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSizes.compactRadius),
            ),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSizes.compactRadius),
            ),
            borderSide: BorderSide(color: AppColors.border),
          ),
          errorMaxLines: 3,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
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
          surfaceTintColor: Colors.transparent,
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
      initialRoute: appState.hasProfile ? '/' : '/setup',
      // Flutter would otherwise put the dashboard underneath /setup.
      onGenerateInitialRoutes: appState.hasProfile
          ? null
          : (_) => [
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: '/setup'),
                builder: buildSetup,
              ),
            ],
      routes: {
        '/setup': buildSetup,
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
