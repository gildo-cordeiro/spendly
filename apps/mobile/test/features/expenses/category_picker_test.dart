import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/features/expenses/category_picker.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../support/fake_api.dart';

Category category(String id, String name, String group) =>
    standardSerializers.deserializeWith(
      Category.serializer,
      categoryJson(id: id, name: name)..['budgetGroup'] = group,
    )!;

void main() {
  final categories = [
    category('c1', 'Moradia', 'NEEDS'),
    category('c2', 'Lazer', 'WANTS'),
    category('c3', 'Reserva', 'SAVINGS'),
  ];

  Future<void> pumpField(
    WidgetTester tester, {
    String? value,
    ValueChanged<String>? onChanged,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          body: CategoryPickerField(
            categories: categories,
            value: value,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('agrupa as categorias por 50/30/20 na folha', (tester) async {
    await pumpField(tester);

    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();

    expect(find.text('NECESSIDADES'), findsOneWidget);
    expect(find.text('DESEJOS'), findsOneWidget);
    expect(find.text('POUPANÇA E INVESTIMENTOS'), findsOneWidget);
    expect(find.text('SEM CLASSIFICAÇÃO'), findsNothing);
    expect(find.byType(CategoryTile), findsNWidgets(3));
  });

  testWidgets('escolhe a categoria e fecha a folha', (tester) async {
    String? picked;
    await pumpField(tester, onChanged: (id) => picked = id);

    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lazer'));
    await tester.pumpAndSettle();

    expect(picked, 'c2');
    expect(find.byType(CategoryPickerSheet), findsNothing);
  });

  testWidgets('marca a categoria escolhida', (tester) async {
    await pumpField(tester, value: 'c1');
    expect(find.text('Moradia'), findsOneWidget);

    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();

    final tile = tester.widget<CategoryTile>(
      find.widgetWithText(CategoryTile, 'Moradia'),
    );
    expect(tile.selected, isTrue);
  });

  testWidgets('mostra o erro e o anuncia ao leitor de tela', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          body: CategoryPickerField(
            categories: categories,
            value: null,
            errorText: 'Escolha a categoria.',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Escolha a categoria.'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(CategoryPickerField)),
      isSemantics(
        label: 'Categoria, nenhuma escolhida. Escolha a categoria.',
        isButton: true,
      ),
    );
  });

  testWidgets('desabilitado não abre a folha', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          body: CategoryPickerField(
            categories: categories,
            value: null,
            enabled: false,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryPickerSheet), findsNothing);
  });
}
