import 'package:material_ui/material_ui.dart';

import '../widgets/design_icon.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import '../widgets/app_drawer.dart';
import '../widgets/category_spending_row.dart';
import '../widgets/rates_banner.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // A replaced screen may still be listening during this route's first build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.appState.loadRates();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final state = widget.appState;
        final profile = state.userProfile;
        final summary = Column(
          children: [
            SummaryCard(
              budget: profile.monthlyBudget,
              spent: state.totalSpent,
              remaining: state.remaining,
              currency: profile.homeCurrency,
              percent: state.percentSpent,
              status: state.budgetStatus,
            ),
            const SizedBox(height: AppSizes.padding),
            RatesBanner(
              status: state.ratesStatus,
              rates: state.rates,
              onRefresh: state.loadRates,
            ),
          ],
        );
        final categories = Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Spending by category',
                        style: AppTextStyles.value,
                      ),
                    ),
                    Text(profile.homeCurrency, style: AppTextStyles.label),
                  ],
                ),
                for (final entry in state.spentByCategory.entries)
                  CategorySpendingRow(
                    category: entry.key,
                    amount: entry.value,
                    total: state.totalSpent,
                    currency: profile.homeCurrency,
                  ),
              ],
            ),
          ),
        );
        return Scaffold(
          appBar: AppBar(
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: 'Open navigation menu',
                icon: const DesignIcon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            title: const Text('CurrencyWise', style: AppTextStyles.title),
            centerTitle: false,
            toolbarHeight: AppSizes.appBarHeight,
            backgroundColor: AppColors.background,
            scrolledUnderElevation: AppSizes.flatElevation,
            actions: [
              IconButton(
                tooltip: 'Refresh exchange rates',
                onPressed: state.ratesStatus == RatesStatus.loading
                    ? null
                    : state.loadRates,
                color: AppColors.primary,
                icon: const DesignIcon(Icons.refresh),
              ),
            ],
          ),
          drawer: AppDrawer(
            profile: profile,
            onAddExpense: () => openAddExpense(context, state),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add expense',
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
            elevation: AppSizes.fabElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.fabRadius),
            ),
            onPressed: () => openAddExpense(context, state),
            child: const DesignIcon(Icons.add),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sectionGap,
                  vertical: AppSizes.padding,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${profile.name}',
                          style: AppTextStyles.title,
                        ),
                        const SizedBox(height: AppSizes.smallGap),
                        Text(
                          'A little clarity for your student life.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: AppSizes.padding),
                        if (constraints.maxWidth >= AppSizes.wideBreakpoint)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 21, child: summary),
                              const SizedBox(width: AppSizes.padding),
                              Expanded(flex: 23, child: categories),
                            ],
                          )
                        else ...[
                          summary,
                          const SizedBox(height: AppSizes.padding),
                          categories,
                        ],
                        // Leave room to scroll the last row above the add button.
                        const SizedBox(
                          height: AppSizes.touchTarget + AppSizes.sectionGap,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
