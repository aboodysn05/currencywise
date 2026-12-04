import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/screens/dashboard_screen.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';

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
  testWidgets('Dashboard shows greeting, totals and placeholder actions', (
    tester,
  ) async {
    final service = FakeRatesService();
    final state = AppState(ratesService: service);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(home: DashboardScreen(appState: state)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello, Abdullah'), findsOneWidget);
    expect(find.text('412.80 JOD'), findsOneWidget);
    expect(find.text('87.20 JOD'), findsOneWidget);
    expect(find.text('82.6% of budget'), findsOneWidget);
    expect(find.textContaining('Near limit'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    expect(find.text('Coming soon'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Currency Converter'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);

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
    final state = AppState(ratesService: FakeRatesService());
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
