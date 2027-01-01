import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/cards/card_invoice_page.dart';
import 'package:spendly/features/cards/cards_page.dart';

import '../../support/fake_api.dart';

const nubankId = 'd0000000-0000-4000-8000-000000000001';
const interId = 'd0000000-0000-4000-8000-000000000002';

Map<String, Object?> invoiceJson({
  String cardId = nubankId,
  String month = '2027-01',
  String status = 'CLOSED',
  List<Map<String, Object?>>? purchases,
}) {
  final items =
      purchases ??
      [
        {
          'expenseId': 'e0000000-0000-4000-8000-000000000001',
          'description': 'Celular',
          'date': '2026-12-12',
          'registeredAt': '2026-12-20T02:00:00Z',
          'installmentNumber': 2,
          'installmentCount': 10,
          'amountCents': 134230,
          'paid': false,
        },
        {
          'expenseId': 'e0000000-0000-4000-8000-000000000002',
          'description': 'Mercado',
          'date': '2026-12-10',
          'registeredAt': '2026-12-28T15:00:00Z',
          'installmentNumber': 1,
          'installmentCount': 1,
          'amountCents': 50000,
          'paid': false,
        },
      ];
  return {
    'cardId': cardId,
    'month': month,
    'closingDate': '2026-12-25',
    'dueDate': '$month-05',
    'amountCents': 184230,
    'status': status,
    'purchases': items,
  };
}

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi()
      ..on(
        'GET /v1/cards',
        (_) => (
          200,
          [cardJson(), cardJson(id: interId, name: 'Inter', lastDigits: null)],
        ),
      )
      ..on(
        'GET /v1/cards/invoices',
        (_) => (
          200,
          [
            {
              'cardId': nubankId,
              'month': '2027-01',
              'dueDate': '2027-01-05',
              'amountCents': 184230,
              'paid': false,
            },
          ],
        ),
      )
      ..on(
        'GET /v1/cards/$nubankId/invoices/2027-01',
        (_) => (200, invoiceJson()),
      )
      ..on(
        'GET /v1/cards/$nubankId/invoices/2027-02',
        (_) =>
            (200, invoiceJson(month: '2027-02', status: 'OPEN', purchases: [])),
      )
      ..on(
        'GET /v1/cards/$interId/invoices/2027-01',
        (_) => (200, invoiceJson(cardId: interId, status: 'PAID')),
      );
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(theme: SpendlyTheme.light(), home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('abre na primeira fatura não paga e mostra os dados', (
    tester,
  ) async {
    await pumpPage(tester, const CardInvoicePage(cardId: nubankId));

    expect(find.text('Janeiro de 2027'), findsOneWidget);
    expect(find.text('Fechada'), findsOneWidget);
    expect(find.text('Fecha 25/12 · vence 05/01'), findsOneWidget);
    expect(find.textContaining('R\$ 1.842,30'), findsOneWidget);
    expect(find.text('Celular'), findsOneWidget);
    expect(
      find.text('Lançada 19/12 · compra 12/12 · parcela 2/10'),
      findsOneWidget,
    );
    expect(find.text('Lançada 28/12 · compra 10/12'), findsOneWidget);
  });

  testWidgets('ordena as compras e abre pelo lançamento', (tester) async {
    await pumpPage(tester, const CardInvoicePage(cardId: nubankId));

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(find.text('Lançamento'), findsOneWidget);
    expect(top('Mercado'), lessThan(top('Celular')));

    await tester.tap(find.byTooltip('Ordenar compras'));
    await tester.pumpAndSettle();
    expect(find.text('Mais recentes primeiro (padrão)'), findsOneWidget);
    await tester.tap(find.text('Menor valor'));
    await tester.pumpAndSettle();
    expect(find.text('Menor valor'), findsOneWidget);
    expect(top('Mercado'), lessThan(top('Celular')));

    await tester.tap(find.byTooltip('Ordenar compras'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data da compra'));
    await tester.pumpAndSettle();
    expect(top('Celular'), lessThan(top('Mercado')));

    await tester.tap(find.byTooltip('Ordenar compras'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nome (A a Z)'));
    await tester.pumpAndSettle();
    expect(top('Celular'), lessThan(top('Mercado')));
  });

  testWidgets('troca de mês e de cartão', (tester) async {
    await pumpPage(tester, const CardInvoicePage(cardId: nubankId));

    await tester.tap(find.byTooltip('Fatura do próximo mês'));
    await tester.pumpAndSettle();
    expect(find.text('Fevereiro de 2027'), findsOneWidget);
    expect(find.text('Aberta'), findsOneWidget);
    expect(find.text('Nenhuma compra nesta fatura.'), findsOneWidget);

    await tester.tap(find.byTooltip('Fatura do mês anterior'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inter'));
    await tester.pumpAndSettle();
    expect(find.text('Paga'), findsOneWidget);
    expect(find.text('Desfazer'), findsOneWidget);
  });

  testWidgets('paga a fatura depois de confirmar', (tester) async {
    api.on(
      'POST /v1/cards/$nubankId/invoices/2027-01/pay',
      (_) => (
        200,
        {'cardId': nubankId, 'month': '2027-01', 'installmentCount': 2},
      ),
    );
    await pumpPage(tester, const CardInvoicePage(cardId: nubankId));

    await tester.tap(find.text('Pagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('POST /v1/cards/$nubankId/invoices/2027-01/pay'),
      hasLength(1),
    );
    expect(
      find.text(
        'Fatura de Janeiro de 2027 do cartão Nubank marcada como paga.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('arquiva o cartão pelo menu', (tester) async {
    api.on(
      'POST /v1/cards/$nubankId/archive',
      (_) => (200, cardJson(archived: true)),
    );
    await pumpPage(tester, const CardInvoicePage(cardId: nubankId));

    await tester.tap(find.byTooltip('Opções do cartão'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivar cartão'));
    await tester.pumpAndSettle();

    expect(
      find.text('Cartão arquivado. As compras dele continuam no histórico.'),
      findsOneWidget,
    );
  });

  testWidgets('tocar no cartão em Cartões abre a fatura', (tester) async {
    await pumpPage(tester, CardsPage(now: () => DateTime(2027, 1, 10)));

    await tester.tap(find.text('Nubank •••• 1234'));
    await tester.pumpAndSettle();

    expect(find.text('Fatura'), findsOneWidget);
    expect(find.text('Janeiro de 2027'), findsOneWidget);
  });
}
