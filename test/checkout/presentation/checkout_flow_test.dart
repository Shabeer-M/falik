import 'package:falik/core/network/mock_server_config.dart';
import 'package:falik/features/products/presentation/widgets/product_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  Future<MockServerConfig> openCheckout(WidgetTester tester) async {
    final config = await pumpApp(tester);
    await tap(tester, find.text('Add'));
    await tap(tester, find.text('View basket'));
    return config;
  }

  Future<void> applyPromo(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tap(tester, find.text('Apply'));
  }

  testWidgets('an empty basket offers no way to order', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('View basket'));

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('Place Order'), findsNothing);
  });

  testWidgets('shows promo errors, then applies a code', (tester) async {
    await openCheckout(tester);

    await applyPromo(tester, 'EXPIRED');
    expect(find.text('This promo code has expired.'), findsOneWidget);

    await applyPromo(tester, 'save10');
    expect(find.text('SAVE10 applied'), findsOneWidget);
    expect(find.text('Discount'), findsOneWidget);
  });

  testWidgets('a network error can be retried to success', (tester) async {
    final config = await openCheckout(tester);

    config.scenario = MockScenario.timeout;
    await tap(tester, find.text('Place Order'));
    expect(find.text("We couldn't place your order"), findsOneWidget);

    config.scenario = MockScenario.normal;
    await tap(tester, find.text('Retry'));
    expect(find.text('Order placed'), findsOneWidget);

    await tap(tester, find.text('Continue Shopping'));
    expect(find.text('0 items'), findsOneWidget);
  });

  testWidgets('a stock rejection updates the basket and the shop', (
    tester,
  ) async {
    final config = await openCheckout(tester);
    await tap(tester, find.byTooltip('Increase quantity'));
    await tap(tester, find.byTooltip('Increase quantity'));
    expect(find.text('Only 3 left'), findsOneWidget);

    config.scenario = MockScenario.stockChanged;
    await tap(tester, find.text('Place Order'));

    expect(
      find.text(
        'Only 2 left of Wireless Headphones. We reduced your quantity from '
        '3 to 2.',
      ),
      findsOneWidget,
    );
    expect(find.text('1 product · 2 of 10 items'), findsOneWidget);
    expect(find.text('Only 2 left'), findsOneWidget);
    expect(find.text('Only 3 left'), findsNothing);

    await tap(tester, find.byTooltip('Back'));
    Finder inHeadphonesRow(String text) => find.descendant(
      of: find.widgetWithText(ProductTile, 'Wireless Headphones'),
      matching: find.text(text),
    );
    expect(inHeadphonesRow('Only 2 left'), findsOneWidget);
  });

  testWidgets('the last row animates out before the empty view', (
    tester,
  ) async {
    await openCheckout(tester);
    await tap(tester, find.byTooltip('Remove Wireless Headphones'));
    await tester.tap(find.text('Remove'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byTooltip('Remove Wireless Headphones'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove Wireless Headphones'), findsNothing);
    expect(find.text('Your basket is empty'), findsOneWidget);
  });

  testWidgets('typing in the promo field keeps the order error', (
    tester,
  ) async {
    final config = await openCheckout(tester);
    await applyPromo(tester, 'NOPE123');
    config.scenario = MockScenario.timeout;
    await tap(tester, find.text('Place Order'));

    await tester.enterText(find.byType(TextField), 'NOPE12');
    await tester.pumpAndSettle();

    expect(find.text("This promo code isn't valid."), findsNothing);
    expect(find.text("We couldn't place your order"), findsOneWidget);
  });

  testWidgets('minus on the last unit asks before removing', (tester) async {
    await openCheckout(tester);

    await tap(tester, find.byTooltip('Remove from basket'));
    await tap(tester, find.text('Keep item'));
    expect(find.text('Place Order'), findsOneWidget);

    await tap(tester, find.byTooltip('Remove from basket'));
    await tap(tester, find.text('Remove'));
    expect(find.text('Your basket is empty'), findsOneWidget);
  });
}
