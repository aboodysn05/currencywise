import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/main.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/utils/constants.dart';

class AccessibleRates extends RatesService {
  @override
  Future<ExchangeRates> fetchRates(String base) async => ExchangeRates(
    baseCode: 'JOD',
    rates: {'JOD': 1, 'USD': 1.41, 'EUR': 1.2},
    lastUpdated: DateTime.now(),
  );
}

double contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first < second ? first : second;
  return (lighter + .05) / (darker + .05);
}

void main() {
  test('actual text and background pairs meet 4.5:1 contrast', () {
    for (final background in [AppColors.surface, AppColors.background]) {
      for (final foreground in [
        AppColors.text,
        AppColors.secondaryText,
        AppColors.primary,
        AppColors.overBudget,
      ]) {
        expect(contrast(foreground, background), greaterThanOrEqualTo(4.5));
      }
    }
    for (final foreground in [
      AppColors.surface,
      AppColors.primaryContainer,
      AppColors.onTrackText,
      AppColors.nearLimitText,
      AppColors.overBudgetText,
    ]) {
      expect(
        contrast(foreground, AppColors.primary),
        greaterThanOrEqualTo(4.5),
      );
    }
    expect(
      contrast(AppColors.text, AppColors.primaryContainer),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(AppColors.primary, AppColors.primaryContainer),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('seven screens have labelled controls and 48 pixel tap targets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState(ratesService: AccessibleRates());
    await tester.pumpWidget(CurrencyWiseApp(appState: state));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('Budget 83 percent spent, near limit')),
      findsOneWidget,
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final route in [
      '/',
      '/add',
      '/expenses',
      '/details',
      '/converter',
      '/settings',
      '/about',
    ]) {
      if (route != '/') {
        navigator.pushReplacementNamed(
          route,
          arguments: route == '/details' ? state.expenses.first : null,
        );
        await tester.pumpAndSettle();
      }
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: route,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: route,
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
