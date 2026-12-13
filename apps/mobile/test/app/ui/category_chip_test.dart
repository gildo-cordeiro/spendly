import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/ui/ui.dart';

import 'pump_ui.dart';

void main() {
  testWidgets('alterna a seleção ao tocar', (tester) async {
    bool? selected;
    await tester.pumpUi(
      CategoryChip(
        label: 'Mercado',
        icon: Icons.shopping_cart,
        onSelected: (value) => selected = value,
      ),
    );

    await tester.tap(find.text('Mercado'));

    expect(selected, isTrue);
    expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
  });

  testWidgets('indica quando está selecionado', (tester) async {
    await tester.pumpUi(
      CategoryChip(label: 'Mercado', selected: true, onSelected: (_) {}),
    );

    expect(tester.widget<FilterChip>(find.byType(FilterChip)).selected, isTrue);
  });
}
