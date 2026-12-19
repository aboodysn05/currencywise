import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/screens/dashboard_screen.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/models/budget_summary.dart';
import 'package:currencywise/utils/constants.dart';
import 'package:currencywise/widgets/budget_progress_bar.dart';

import 'sample_state.dart';

class FakeRatesService extends RatesService {
  bool fail = false;

  @override
  Future<ExchangeRates> fetchRates(String base) async {
    if (fail) throw Exception('Offline');
    return ExchangeRates(
      baseCode: base,
      rates: {'JOD': 1, 'USD': 1.41},
      lastUpdated: DateTime(2026, 12, 4),
    );
  }
}

void main() {
  testWidgets(
    'Budget fill animates from zero and then from the previous fill',
    (tester) async {
      Future<void> showBar(double percent, BudgetStatus status) {
        return tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BudgetProgressBar(percent: percent, status: status),
            ),
          ),
        );
      }

      LinearProgressIndicator bar() {
        return tester.widget(find.byType(LinearProgressIndicator));
      }

      await showBar(20, BudgetStatus.onTrack);
      expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
      expect(bar().value, 0);
      await tester.pump(progressDuration ~/ 2);
      expect(bar().value, closeTo(0.1, 0.001));
      await tester.pumpAndSettle();

      await showBar(80, BudgetStatus.nearLimit);
      expect(bar().value, 0.2);
      await tester.pump(progressDuration ~/ 2);
      expect(bar().value, closeTo(0.5, 0.001));
      await tester.pumpAndSettle();
      expect(bar().value, 0.8);

      await showBar(125, BudgetStatus.overBudget);
      await tester.pumpAndSettle();
      expect(bar().value, 1);
      expect(bar().color, AppColors.overBudget);
      expect(bar().semanticsLabel, 'Budget 125 percent spent, over budget');
      expect(find.text('125.0% of budget'), findsOneWidget);
      expect(find.textContaining('Over budget'), findsOneWidget);

      for (final invalid in [double.nan, double.infinity, -1.0]) {
        await showBar(invalid, BudgetStatus.onTrack);
        await tester.pumpAndSettle();
        expect(bar().value, 0);
        expect(find.text('0.0% of budget'), findsOneWidget);
      }
    },
  );

  testWidgets('Removing the dashboard during entry stops its ticker', (
    tester,
  ) async {
    final state = sampleState(ratesService: FakeRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(home: DashboardScreen(appState: state)),
    );
    await tester.pump(dashboardEntranceDuration ~/ 2);
    final fade = tester.widget<FadeTransition>(
      find.byKey(const ValueKey('dashboardCards')),
    );
    expect(fade.opacity.status, AnimationStatus.forward);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('Dashboard shows greeting, totals and drawer', (tester) async {
    final service = FakeRatesService();
    final state = sampleState(ratesService: service);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(home: DashboardScreen(appState: state)),
    );
    final cards = find.byKey(const ValueKey('dashboardCards'));
    final fade = tester.widget<FadeTransition>(cards);
    expect(fade.opacity.value, 0);
    await tester.pump(dashboardEntranceDuration ~/ 2);
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    final midwaySize = tester.getSize(cards);
    expect(find.text('Spending by category'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(fade.opacity.value, 1);
    expect(tester.getSize(cards), midwaySize);
    expect(find.text('Hello, Abdullah'), findsOneWidget);
    expect(find.text('412.80 JOD'), findsOneWidget);
    expect(find.text('87.20 JOD'), findsOneWidget);
    expect(find.text('82.6% of budget'), findsOneWidget);
    expect(find.textContaining('Near limit'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Abdullah'), findsOneWidget);

    service.fail = true;
    await state.loadRates();
    await tester.pumpAndSettle();
    expect(find.textContaining('(using older rates)'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(state.rates, isNotNull);
  });

  testWidgets('Dashboard fits a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = sampleState(ratesService: FakeRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(home: DashboardScreen(appState: state)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello, Abdullah'), findsOneWidget);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bills'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
