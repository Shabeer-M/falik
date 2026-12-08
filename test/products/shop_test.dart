import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/products/presentation/screens/product_detail_screen.dart';
import 'package:falik/features/products/presentation/widgets/product_grid_card.dart';
import 'package:falik/features/products/presentation/widgets/product_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

void main() {
  testWidgets('the grid shows the same basket as the list', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Add'));
    await tap(tester, find.byTooltip('Show as grid'));

    expect(find.byType(ProductTile), findsNothing);
    final headphones = find.widgetWithText(
      ProductGridCard,
      'Wireless Headphones',
    );
    expect(
      find.descendant(of: headphones, matching: find.text('1')),
      findsOneWidget,
    );

    await tap(tester, find.byTooltip('Increase quantity'));
    expect(find.text('2 items'), findsOneWidget);
  });

  testWidgets('the product page adds the product it shows', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Minimal Desk Lamp'));
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.text('AED 129.00'), findsOneWidget);

    await tap(tester, find.text('Add'));

    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('AED 150.45'), findsOneWidget); // + delivery and VAT
  });

  testWidgets('minus on the last unit removes the product', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Add'));
    await tap(tester, find.byTooltip('Remove from basket'));

    expect(find.text('0 items'), findsOneWidget);
  });

  testWidgets('a failed page offers Retry, which loads it', (tester) async {
    final config = await pumpApp(tester);
    config.scenario = MockScenario.serverError;
    final retry = find.text("Couldn't load more. Retry");
    for (var i = 0; i < 20 && retry.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
    }
    expect(retry, findsOneWidget);

    config.scenario = MockScenario.normal;
    await tap(tester, retry);

    expect(retry, findsNothing);
    final bloc = tester
        .element(find.byType(CustomScrollView))
        .read<CheckoutBloc>();
    expect(bloc.state.products.length, greaterThan(20));
  });

  testWidgets('scrolling loads all 100 products', (tester) async {
    await pumpApp(tester);

    final end = find.text('All 100 products shown');
    for (var i = 0; i < 100 && end.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(end, findsOneWidget);
  });
}
