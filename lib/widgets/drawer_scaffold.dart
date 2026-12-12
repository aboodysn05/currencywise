import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import 'app_drawer.dart';
import 'design_icon.dart';

class DrawerScaffold extends StatelessWidget {
  const DrawerScaffold({
    super.key,
    required this.appState,
    required this.title,
    required this.bodyBuilder,
    this.drawerItem,
    this.showRefresh = false,
    this.showAddExpense = false,
  });

  final AppState appState;
  final String title;
  final WidgetBuilder bodyBuilder;
  final String? drawerItem;
  final bool showRefresh;
  final bool showAddExpense;

  bool get _isDashboard => drawerItem == 'Dashboard';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        void addExpense() => openAddExpense(context, appState);

        return Scaffold(
          appBar: _buildAppBar(),
          drawer: AppDrawer(
            profile: appState.userProfile,
            currentItem: drawerItem ?? title,
            onAddExpense: addExpense,
          ),
          floatingActionButton: showAddExpense
              ? FloatingActionButton(
                  tooltip: 'Add expense',
                  elevation: _isDashboard ? AppSizes.fabElevation : null,
                  onPressed: addExpense,
                  child: const DesignIcon(Icons.add),
                )
              : null,
          body: bodyBuilder(context),
        );
      },
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: Builder(
        builder: (context) => IconButton(
          tooltip: 'Open navigation menu',
          icon: const DesignIcon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: Text(title),
      scrolledUnderElevation: _isDashboard ? AppSizes.flatElevation : null,
      actions: [
        if (showRefresh)
          IconButton(
            tooltip: 'Refresh exchange rates',
            onPressed: appState.ratesStatus == RatesStatus.loading
                ? null
                : appState.loadRates,
            color: _isDashboard ? AppColors.primary : null,
            icon: DesignIcon(
              Icons.refresh,
              color: _isDashboard ? null : AppColors.primary,
            ),
          ),
      ],
    );
  }
}
