import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/utils/upper_case_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatMoney formats fils as AED', () {
    expect(formatMoney(0), 'AED 0.00');
    expect(formatMoney(5), 'AED 0.05');
    expect(formatMoney(124900), 'AED 1,249.00');
  });

  test('UpperCaseFormatter capitalises and keeps the cursor', () {
    final value = const UpperCaseFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: 'save10',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );

    expect(value.text, 'SAVE10');
    expect(value.selection.baseOffset, 3);
  });
}
