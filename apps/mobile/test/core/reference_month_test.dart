import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/date/reference_month.dart';

void main() {
  test('vira o ano nas duas direções', () {
    expect(const ReferenceMonth(2026, 12).next, const ReferenceMonth(2027, 1));
    expect(
      const ReferenceMonth(2027, 1).previous,
      const ReferenceMonth(2026, 12),
    );
  });

  test('converte de e para o formato da API', () {
    expect(const ReferenceMonth(2026, 3).toApi(), '2026-03');
    expect(ReferenceMonth.parse('2026-03'), const ReferenceMonth(2026, 3));
    expect(() => ReferenceMonth.parse('2026-13'), throwsFormatException);
  });

  test('ordena por ano e mês', () {
    expect(
      const ReferenceMonth(2026, 12).compareTo(const ReferenceMonth(2027, 1)),
      lessThan(0),
    );
  });

  test('tem rótulo em pt-BR', () {
    expect(const ReferenceMonth(2026, 3).label, 'Março de 2026');
  });

  test('cria a partir de uma data', () {
    expect(
      ReferenceMonth.fromDate(DateTime(2026, 12, 31, 23, 59)),
      const ReferenceMonth(2026, 12),
    );
  });

  test('tem rótulo curto em pt-BR', () {
    expect(const ReferenceMonth(2026, 3).shortLabel, 'mar. 2026');
  });
}
