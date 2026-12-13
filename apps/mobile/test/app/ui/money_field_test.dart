import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('formata dígitos como centavos e informa o valor', (
    tester,
  ) async {
    int? cents;
    await tester.pumpUi(
      MoneyField(label: 'Valor', onChanged: (value) => cents = value),
    );

    await tester.enterText(find.byType(TextFormField), '123456');

    expect(find.text('1.234,56'), findsOneWidget);
    expect(find.text('R\$ '), findsOneWidget);
    expect(cents, 123456);
  });

  testWidgets('mostra o valor inicial', (tester) async {
    await tester.pumpUi(
      MoneyField(label: 'Valor', initialCents: 990, onChanged: (_) {}),
    );

    expect(find.text('9,90'), findsOneWidget);
  });

  testWidgets('valida pelo valor em centavos', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpUi(
      Form(
        key: formKey,
        child: MoneyField(
          label: 'Valor',
          onChanged: (_) {},
          validator: (cents) =>
              cents == null || cents == 0 ? 'Informe um valor' : null,
        ),
      ),
    );

    formKey.currentState!.validate();
    await tester.pump();

    expect(find.text('Informe um valor'), findsOneWidget);
  });

  group('CentsInputFormatter', () {
    final formatter = CentsInputFormatter();

    TextEditingValue format(String text, [String old = '']) =>
        formatter.formatEditUpdate(
          TextEditingValue(text: old),
          TextEditingValue(text: text),
        );

    test('ignora o que não é dígito e zeros à esquerda', () {
      expect(format('00a1,5').text, '0,15');
    });

    test('apagar tudo deixa o campo vazio', () {
      expect(format('').text, '');
      expect(CentsInputFormatter.parse(''), isNull);
    });

    test('recusa mais de 11 dígitos', () {
      expect(format('123456789012', '999.999.999,99').text, '999.999.999,99');
    });
  });
}
