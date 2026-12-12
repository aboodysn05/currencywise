import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/main.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/models/exchange_rates.dart';

class LayoutRates extends RatesService {
  @override
  Future<ExchangeRates> fetchRates(String base) async => ExchangeRates(
    baseCode: 'USD',
    rates: {'JOD': .709, 'USD': 1, 'EUR': .85},
    lastUpdated: DateTime(2026, 12, 4),
  );
}

void main() {
  for (final width in [360.0, 412.0, 768.0, 1024.0]) {
    for (final portrait in [true, false]) {
      testWidgets(
        'all seven screens at $width ${portrait ? 'portrait' : 'landscape'}, text scale 1.3',
        (tester) async {
          final size = Size(width, portrait ? width * 1.7 : width * .67);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final state = AppState(ratesService: LayoutRates());
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(1.3),
              ),
              child: CurrencyWiseApp(appState: state),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'Dashboard');
          expect(
            MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first))
                .scale(10),
            13,
          );
          final navigator = tester.state<NavigatorState>(
            find.byType(Navigator),
          );
          for (final route in [
            '/add',
            '/expenses',
            '/details',
            '/converter',
            '/settings',
            '/about',
          ]) {
            navigator.pushReplacementNamed(
              route,
              arguments: route == '/details' ? state.expenses.first : null,
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: route);
            final scrolls = find.byType(SingleChildScrollView);
            if (scrolls.evaluate().isNotEmpty) {
              final vertical = scrolls.evaluate().where(
                (e) =>
                    (e.widget as SingleChildScrollView).scrollDirection ==
                    Axis.vertical,
              );
              if (vertical.isNotEmpty) {
                await tester.drag(
                  find.byWidget(vertical.first.widget),
                  const Offset(0, -1000),
                );
                await tester.pumpAndSettle();
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '$route scrolled',
                );
              }
            }
            for (final button in find.byType(IconButton).evaluate()) {
              expect((button.widget as IconButton).tooltip, isNotNull);
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
