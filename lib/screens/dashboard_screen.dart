import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../widgets/drawer_scaffold.dart';
import '../widgets/screen_content.dart';
import '../widgets/category_spending_row.dart';
import '../widgets/rates_banner.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

//lets this state object provide a ticker for one animation controller. A ticker drives animation updates over time.

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller; //controller that manages the animation's state and timing
  late final CurvedAnimation _cardOpacity; //maps the progress onto an opacity animation with a curve for smooth transitions

  @override
  void initState() {
    super.initState();
    // Start once per screen so rate updates do not replay the entrance.
    _controller = AnimationController(
      vsync: this, //uses the current state object as the ticker provider for animation updates
      duration: dashboardEntranceDuration, //constant that defines how long the entrance animation should take
    );
    _cardOpacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward(); //starts the controller moving from its beginning to its end.

    // A replaced screen may still be listening during this route's first build.
    //_ means the callback’s timestamp argument isn’t used.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.appState.loadRates();
    });
  }

  //Flutter calls dispose() when this screen is permanently removed.

  @override
  void dispose() {
    _cardOpacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DrawerScaffold(
      appState: widget.appState,
      title: 'CurrencyWise',
      drawerItem: 'Dashboard',
      showAddExpense: true,
      showRefresh: true,
      bodyBuilder: (context) => LayoutBuilder(
        builder: (context, constraints) => _buildContent(constraints.maxWidth),
      ),
    );
  }

  Widget _buildContent(double width) {
    final state = widget.appState;
    final profile = state.userProfile;
    final budget = state.monthlySummary;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sectionGap,
        vertical: AppSizes.padding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello, ${profile.name}', style: AppTextStyles.title),
              const SizedBox(height: AppSizes.smallGap),
              Text(
                'A little clarity for your student life.',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: AppSizes.padding),
              FadeTransition(
                key: const ValueKey('dashboardCards'),
                opacity: _cardOpacity,
                child: _buildCards(budget, width),
              ),
              // Leave room to scroll the last row above the add button.
              const SizedBox(
                height: AppSizes.touchTarget + AppSizes.sectionGap,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCards(BudgetSummary budget, double width) {
    final summary = _buildSummary(budget);
    final categories = _buildCategories(budget);
    if (width >= AppSizes.wideBreakpoint) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: AppSizes.summaryFlex, child: summary),
          const SizedBox(width: AppSizes.padding),
          Expanded(flex: AppSizes.categoriesFlex, child: categories),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        summary,
        const SizedBox(height: AppSizes.padding),
        categories,
      ],
    );
  }

  Widget _buildSummary(BudgetSummary budget) {
    final state = widget.appState;
    final profile = state.userProfile;
    return Column(
      children: [
        SummaryCard(summary: budget, currency: profile.homeCurrency),
        const SizedBox(height: AppSizes.padding),
        RatesBanner(
          status: state.ratesStatus,
          rates: state.rates,
          onRefresh: state.loadRates,
        ),
      ],
    );
  }

  Widget _buildCategories(BudgetSummary budget) {
    final state = widget.appState;
    final profile = state.userProfile;
    return SectionCard(
      padding: AppSizes.padding,
      alignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Spending by category', style: AppTextStyles.value),
            ),
            Text(profile.homeCurrency, style: AppTextStyles.label),
          ],
        ),
        for (final entry in budget.spentByCategory.entries)
          CategorySpendingRow(
            category: entry.key,
            amount: entry.value,
            total: budget.totalSpent,
            currency: profile.homeCurrency,
          ),
      ],
    );
  }
}
