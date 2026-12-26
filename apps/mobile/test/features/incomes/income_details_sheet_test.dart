import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/features/incomes/income_details_sheet.dart';
import 'package:spendly_api/spendly_api.dart';

Income income({bool recurring = false, String? until}) => Income(
  (b) => b
    ..id = '10000000-0000-4000-8000-000000000001'
    ..description = 'Pix de Maria Exemplo'
    ..amountCents = 15500
    ..date = Date(2026, 12, 26)
    ..referenceMonth = '2026-12'
    ..recurring = recurring
    ..recurringUntil = until
    ..createdAt = DateTime.utc(2026, 12, 26),
);

Future<void> pump(
  WidgetTester tester,
  Income value, {
  VoidCallback? onEdit,
  VoidCallback? onDelete,
  String? categoryName = 'Salário',
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: IncomeDetailsSheet(
        income: value,
        categoryName: categoryName,
        onEdit: onEdit ?? () {},
        onDelete: onDelete ?? () {},
      ),
    ),
  ),
);

void main() {
  testWidgets('mostra valor, categoria, data, mês e ações', (tester) async {
    await pump(tester, income());

    expect(find.text('Pix de Maria Exemplo'), findsOneWidget);
    expect(find.textContaining('155,00'), findsOneWidget);
    expect(find.text('Salário'), findsOneWidget);
    expect(find.text('26/12/2026'), findsOneWidget);
    expect(find.text('Não'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Excluir'), findsOneWidget);
  });

  testWidgets('receita fixa mostra até quando se repete', (tester) async {
    await pump(tester, income(recurring: true, until: '2027-12'));

    expect(find.text('Todo mês, até 12/2027'), findsOneWidget);
  });

  testWidgets('sem categoria some a linha', (tester) async {
    await pump(tester, income(), categoryName: null);

    expect(find.text('Categoria'), findsNothing);
  });

  testWidgets('Editar e Excluir chamam seus callbacks', (tester) async {
    var edited = 0;
    var deleted = 0;
    await pump(
      tester,
      income(),
      onEdit: () => edited++,
      onDelete: () => deleted++,
    );

    await tester.tap(find.text('Editar'));
    await tester.tap(find.text('Excluir'));

    expect(edited, 1);
    expect(deleted, 1);
  });
}
