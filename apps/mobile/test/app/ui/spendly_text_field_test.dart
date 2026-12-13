import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('mostra rótulo, repassa texto e exibe erro', (tester) async {
    String? typed;
    await tester.pumpUi(
      SpendlyTextField(
        label: 'Descrição',
        errorText: 'Informe a descrição',
        onChanged: (value) => typed = value,
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Mercado');

    expect(find.text('Descrição'), findsOneWidget);
    expect(find.text('Informe a descrição'), findsOneWidget);
    expect(typed, 'Mercado');
  });

  testWidgets('roda o validador do formulário', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpUi(
      Form(
        key: formKey,
        child: SpendlyTextField(
          label: 'Descrição',
          validator: (value) =>
              (value ?? '').isEmpty ? 'Campo obrigatório' : null,
        ),
      ),
    );

    formKey.currentState!.validate();
    await tester.pump();

    expect(find.text('Campo obrigatório'), findsOneWidget);
  });
}
