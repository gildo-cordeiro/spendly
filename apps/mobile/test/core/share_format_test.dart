import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/format/share_format.dart';

void main() {
  test('formata pontos-base como porcentagem', () {
    expect(formatShare(0), '0%');
    expect(formatShare(10000), '100%');
    expect(formatShare(1250), '12,5%');
    expect(formatShare(3022), '30,22%');
    expect(formatShare(5), '0,05%');
  });
}
