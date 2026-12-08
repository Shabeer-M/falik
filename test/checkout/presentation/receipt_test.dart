import 'package:falik/features/checkout/presentation/screens/order_confirmation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/orders.dart';

/// The row labelled [label] must show [amount].
void expectRow(String label, String amount) => expect(
  find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
    matching: find.text(amount),
  ),
  findsOneWidget,
  reason: '$label should be $amount',
);

void main() {
  testWidgets('shows the delivery fee and no empty discount row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: OrderConfirmationScreen(order: orderOf(), items: [item('a', 1)]),
      ),
    );
    await tester.pumpAndSettle();

    expectRow('Subtotal', 'AED 10.00');
    expectRow('Delivery fee', 'AED 15.00');
    expectRow('VAT (5%)', 'AED 0.50');
    expectRow('Order total', 'AED 25.50');
    expect(find.text('Discount'), findsNothing);
  });

  testWidgets('a placed order with a promo adds up', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Add'));
    await tap(tester, find.text('View basket'));
    await tester.enterText(find.byType(TextField), 'SAVE10');
    await tap(tester, find.text('Apply'));
    await tap(tester, find.text('Place Order'));

    // 349.00 - 34.90 + free delivery + 15.71 VAT (15.705 rounded up).
    expectRow('Subtotal', 'AED 349.00');
    expectRow('Discount', '-AED 34.90');
    expectRow('Delivery fee', 'Free');
    expectRow('VAT (5%)', 'AED 15.71');
    expectRow('Order total', 'AED 329.81');
  });
}
