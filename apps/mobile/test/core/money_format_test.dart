import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/format/money_format.dart';

void main() {
  test('formata centavos no padrão brasileiro', () {
    expect(formatCents(0), '0,00');
    expect(formatCents(5), '0,05');
    expect(formatCents(123456), '1.234,56');
    expect(formatCents(100000000), '1.000.000,00');
    expect(formatCents(-1999), '-19,99');
  });

  test('formata como moeda', () {
    expect(formatBrl(123456), 'R\$ 1.234,56');
    expect(formatBrl(-500), '-R\$ 5,00');
  });
}
