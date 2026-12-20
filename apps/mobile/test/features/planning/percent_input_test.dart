import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/features/planning/percent_input.dart';

void main() {
  test('converte percentuais digitados em pontos-base', () {
    expect(parsePercentBasisPoints('50'), 5000);
    expect(parsePercentBasisPoints('12,5'), 1250);
    expect(parsePercentBasisPoints('12.55'), 1255);
    expect(parsePercentBasisPoints(' 100 '), 10000);
    expect(parsePercentBasisPoints('0'), 0);
  });

  test('rejeita texto que não é percentual', () {
    expect(parsePercentBasisPoints(''), isNull);
    expect(parsePercentBasisPoints('abc'), isNull);
    expect(parsePercentBasisPoints('1,234'), isNull);
    expect(parsePercentBasisPoints('1000'), isNull);
    expect(parsePercentBasisPoints('-5'), isNull);
  });

  test('mostra pontos-base como percentual de campo', () {
    expect(percentFieldText(5000), '50');
    expect(percentFieldText(1250), '12,5');
    expect(percentFieldText(1255), '12,55');
    expect(percentFieldText(0), '0');
  });
}
