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
import 'utils/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); //connects Dart to Flutter's engine, Without this line, calling storage before runApp can crash
  final state = await AppState.load(StorageService()); //creates the object that reads and writes the device storage
  runApp(CurrencyWiseApp(appState: state));
}

class CurrencyWiseApp extends StatefulWidget {
  const CurrencyWiseApp({super.key, required this.appState});
  final AppState appState;

  @override
  State<CurrencyWiseApp> createState() => _CurrencyWiseAppState();
}

class _CurrencyWiseAppState extends State<CurrencyWiseApp> {
  AppState get appState => widget.appState; //This getter is a shortcut so you can write appState instead of widget.appState everywhere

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
      builder: _buildWithStorageWarning,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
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

  Widget _buildWithStorageWarning(BuildContext context, Widget? child) {
    return ListenableBuilder(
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
    );
  }
}
