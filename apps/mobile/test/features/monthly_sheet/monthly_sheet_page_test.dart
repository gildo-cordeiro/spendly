import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/expenses/expense_details_sheet.dart';
import 'package:spendly/features/monthly_sheet/monthly_sheet_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/expenses';
const summary = 'GET /v1/summaries/2026-12';
const categories = 'GET /v1/categories';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const pay = 'POST /v1/expenses/$expenseId/installments/2/pay';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
    api
      ..on(summary, (_) => (200, summaryJson()))
      ..on(categories, (_) => (200, [categoryJson()]));
  });

  Future<void> pumpSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: MonthlySheetPage(
            month: const ReferenceMonth(2026, 12),
            now: () => DateTime(2026, 12, 14, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, Object?> installmentExpense({
    bool secondPaid = false,
  }) => expenseJson(
    description: 'Geladeira',
    amountCents: 300000,
    installmentCount: 3,
    paymentMethod: 'CREDIT',
    date: '2026-11-10',
    installments: [
      installmentJson(amountCents: 100000, dueDate: '2026-11-10', paid: true),
      installmentJson(
        number: 2,
        amountCents: 100000,
        dueDate: '2026-12-10',
        paid: secondPaid,
      ),
      installmentJson(number: 3, amountCents: 100000, dueDate: '2027-01-10'),
    ],
  );

  testWidgets('mostra o resumo da API e a parcela do mês', (tester) async {
    api.on(
      list,
      (_) => (200, [monthlyExpenseJson(installmentExpense(), installment: 2)]),
    );

    await pumpSheet(tester);

    expect(find.text('R\$ 429,90'), findsOneWidget);
    expect(find.text('R\$ 300,00'), findsOneWidget);
    expect(find.text('Geladeira'), findsOneWidget);
    expect(find.text('R\$ 1.000,00'), findsOneWidget);
    expect(find.text('Parcela 2 de 3 · total R\$ 3.000,00'), findsOneWidget);
    expect(
      find.text('Alimentação · Crédito · vence 10/12/2026'),
      findsOneWidget,
    );
    expect(find.text('Pendente'), findsWidgets);
  });

  testWidgets('mostra o cartão nos detalhes só quando a despesa tem um', (
    tester,
  ) async {
    api.on(
      list,
      (_) => (
        200,
        [
          monthlyExpenseJson(
            expenseJson(
              description: 'Petlove Saúde',
              paymentMethod: 'CREDIT',
              card: cardJson(),
            ),
          ),
          monthlyExpenseJson(
            expenseJson(
              id: 'e0000000-0000-4000-8000-000000000002',
              description: 'Padaria',
            ),
          ),
        ],
      ),
    );
    await pumpSheet(tester);
    Finder inSheet(String text) => find.descendant(
      of: find.byType(ExpenseDetailsSheet),
      matching: find.text(text),
    );

    await tester.tap(find.text('Petlove Saúde'));
    await tester.pumpAndSettle();
    expect(inSheet('Cartão'), findsOneWidget);
    expect(inSheet('Nubank •••• 1234'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Padaria'));
    await tester.pumpAndSettle();
    expect(inSheet('Forma de pagamento'), findsOneWidget);
    expect(inSheet('Cartão'), findsNothing);
  });

  testWidgets('troca Crédito pelo nome do cartão na linha da despesa', (
    tester,
  ) async {
    api.on(
      list,
      (_) => (
        200,
        [
          monthlyExpenseJson(
            expenseJson(
              description: 'Petlove Saúde',
              paymentMethod: 'CREDIT',
              card: cardJson(),
            ),
          ),
        ],
      ),
    );

    await pumpSheet(tester);

    expect(find.text('Nubank'), findsOneWidget);
    expect(find.textContaining('Crédito'), findsNothing);
  });

  testWidgets('marca a parcela como paga', (tester) async {
    var paid = false;
    api.on(
      list,
      (_) => (
        200,
        [
          monthlyExpenseJson(
            installmentExpense(secondPaid: paid),
            installment: 2,
          ),
        ],
      ),
    );
    api.on(pay, (_) {
      paid = true;
      return (200, installmentExpense(secondPaid: true));
    });
    await pumpSheet(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Pendente'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(pay), hasLength(1));
    expect(find.widgetWithText(TextButton, 'Paga'), findsOneWidget);
  });

  testWidgets('volta a parcela para pendente', (tester) async {
    const unpay = 'POST /v1/expenses/$expenseId/installments/2/unpay';
    api.on(
      list,
      (_) => (
        200,
        [
          monthlyExpenseJson(
            installmentExpense(secondPaid: true),
            installment: 2,
          ),
        ],
      ),
    );
    api.on(unpay, (_) => (200, installmentExpense()));
    await pumpSheet(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Paga'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(unpay), hasLength(1));
  });

  testWidgets('filtra por forma de pagamento pela API', (tester) async {
    api.on(list, (request) {
      final method = request.queryParameters['paymentMethod'];
      return (
        200,
        [
          if (method == null || method == 'PIX')
            monthlyExpenseJson(expenseJson()),
        ],
      );
    });
    await pumpSheet(tester);
    expect(find.text('Mercado'), findsOneWidget);

    await tester.tap(find.text('Pagamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crédito'));
    await tester.pumpAndSettle();

    expect(find.text('Pagamento: Crédito'), findsOneWidget);
    expect(find.text('Nenhuma despesa com esses filtros.'), findsOneWidget);
    expect(find.textContaining('sem os filtros'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('filtra por status sem chamar a API de novo', (tester) async {
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    await pumpSheet(tester);
    final calls = api.requestsTo(list).length;

    await tester.tap(find.text('Status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pagas'));
    await tester.pumpAndSettle();

    expect(find.text('Mercado'), findsNothing);
    expect(api.requestsTo(list), hasLength(calls));
  });

  testWidgets('não estoura o layout numa tela de 320dp', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    api.on(
      list,
      (_) => (200, [monthlyExpenseJson(installmentExpense(), installment: 2)]),
    );

    await pumpSheet(tester);

    expect(tester.takeException(), isNull);
  });
}
