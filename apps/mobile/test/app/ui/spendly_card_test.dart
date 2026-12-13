import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('mostra título e conteúdo', (tester) async {
    await tester.pumpUi(
      const SpendlyCard(title: 'Resumo', child: Text('R\$ 0,00')),
    );

    expect(find.text('Resumo'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);
  });

  testWidgets('é tocável quando recebe onTap', (tester) async {
    var taps = 0;
    await tester.pumpUi(
      SpendlyCard(onTap: () => taps++, child: const Text('Mercado')),
    );

    await tester.tap(find.text('Mercado'));

    expect(taps, 1);
  });

  testWidgets('não tem sombra', (tester) async {
    await tester.pumpUi(const SpendlyCard(child: Text('x')));

    final material = tester.widget<Material>(
      find.descendant(of: find.byType(Card), matching: find.byType(Material)),
    );
    expect(material.elevation, 0);
  });
}
