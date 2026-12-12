import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/main.dart';
import 'package:currencywise/utils/constants.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/models/exchange_rates.dart';

class PreviewRates extends RatesService {
  @override
  Future<ExchangeRates> fetchRates(String base) async => ExchangeRates(
    baseCode: 'USD',
    rates: {'USD': 1, 'JOD': .709, 'EUR': .85},
    lastUpdated: DateTime(2026, 12, 4, 9, 41),
  );
}

void main() {
  testWidgets('render all seven screens with the bundled font', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final font = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final state = AppState(ratesService: PreviewRates());
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: CurrencyWiseApp(appState: state),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      for (final asset in designIconAssets.values) {
        await precacheImage(AssetImage(asset), key.currentContext!);
      }
    });
    await tester.pumpAndSettle();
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
        navigator.pushNamed(
          route,
          arguments: route == '/details' ? state.expenses.first : null,
        );
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: route);
      if (const bool.fromEnvironment('CAPTURE_VISUALS')) {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final name = route == '/' ? 'dashboard' : route.substring(1);
          final file = File('build/visual_review/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      if (route != '/') {
        navigator.pop();
        await tester.pumpAndSettle();
      }
    }
    debugDisableShadows = true;
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
