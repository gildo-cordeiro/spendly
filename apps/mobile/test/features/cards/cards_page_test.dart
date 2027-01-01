import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/cards/cards_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/cards';
const nubankId = 'd0000000-0000-4000-8000-000000000001';

final sheetScrollable = find.descendant(
  of: find.byType(BottomSheet),
  matching: find.byType(Scrollable),
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi()
      ..on(
        list,
        (_) => (
          200,
          [
            cardJson(),
            cardJson(
              id: 'd0000000-0000-4000-8000-000000000002',
              name: 'Inter',
              lastDigits: null,
              archived: true,
            ),
          ],
        ),
      );
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: CardsPage(now: () => DateTime(2027, 1, 10)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lista cartões ativos com fechamento e vencimento', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Nubank •••• 1234'), findsOneWidget);
    expect(find.text('Mastercard'), findsOneWidget);
    expect(find.text('Fecha dia 25'), findsOneWidget);
    expect(find.text('Vence dia 5'), findsOneWidget);
    expect(find.text('Arquivados (1)'), findsOneWidget);
    expect(find.text('Inter'), findsNothing);
  });

  testWidgets('reativa um cartão arquivado e avisa', (tester) async {
    api.on(
      'POST /v1/cards/d0000000-0000-4000-8000-000000000002/unarchive',
      (_) => (200, cardJson(name: 'Inter', archived: false)),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Arquivados (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Reativar Inter'));
    await tester.pumpAndSettle();

    expect(find.text('Cartão reativado.'), findsOneWidget);
  });

  testWidgets('mostra a fatura em aberto e marca como paga após confirmar', (
    tester,
  ) async {
    api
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
        'POST /v1/cards/$nubankId/invoices/2027-01/pay',
        (_) => (
          200,
          {'cardId': nubankId, 'month': '2027-01', 'installmentCount': 2},
        ),
      );
    await pumpPage(tester);

    expect(find.textContaining('R\$ 1.842,30'), findsWidgets);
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

  testWidgets('fatura paga mostra Desfazer', (tester) async {
    api
      ..on(
        'GET /v1/cards/invoices',
        (_) => (
          200,
          [
            {
              'cardId': nubankId,
              'month': '2027-01',
              'dueDate': '2027-01-05',
              'amountCents': 56000,
              'paid': true,
            },
          ],
        ),
      )
      ..on(
        'POST /v1/cards/$nubankId/invoices/2027-01/unpay',
        (_) => (
          200,
          {'cardId': nubankId, 'month': '2027-01', 'installmentCount': 1},
        ),
      );
    await pumpPage(tester);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Pagamento da fatura de Janeiro de 2027 do cartão Nubank desfeito.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('mostra só a fatura do mês e as vencidas em aberto', (
    tester,
  ) async {
    api.on(
      'GET /v1/cards/invoices',
      (_) => (
        200,
        [
          for (final (month, paid, cents) in [
            ('2026-11', false, 11100),
            ('2026-12', true, 22200),
            ('2027-01', true, 33300),
            ('2027-02', false, 44400),
          ])
            {
              'cardId': nubankId,
              'month': month,
              'dueDate': '$month-05',
              'amountCents': cents,
              'paid': paid,
            },
        ],
      ),
    );
    await pumpPage(tester);

    expect(find.textContaining('R\$ 111,00'), findsWidgets);
    expect(find.textContaining('R\$ 333,00'), findsWidgets);
    expect(find.textContaining('R\$ 222,00'), findsNothing);
    expect(find.textContaining('R\$ 444,00'), findsNothing);
  });

  testWidgets('cadastra um cartão pelo formulário', (tester) async {
    api.on('POST /v1/cards', (_) => (201, cardJson(name: 'Itaú')));
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpPage(tester);

    await tester.tap(find.text('Novo cartão'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Itaú');
    await tester.tap(find.text('Visa'));
    await tester.pump();
    await tester.ensureVisible(find.bySemanticsLabel('Verde'));
    await tester.tap(find.bySemanticsLabel('Verde'));
    await tester.pump();
    await tester.ensureVisible(find.text('Dia de fechamento'));
    await tester.tap(find.text('Dia de fechamento'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dia 10'),
      100,
      scrollable: sheetScrollable,
    );
    await tester.tap(find.text('Dia 10'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dia de vencimento'));
    await tester.tap(find.text('Dia de vencimento'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Dia 3'),
      100,
      scrollable: sheetScrollable,
    );
    await tester.tap(find.text('Dia 3'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar cartão'));
    await tester.tap(find.text('Salvar cartão'));
    await tester.pumpAndSettle();

    expect(api.requestsTo('POST /v1/cards').single.data, {
      'name': 'Itaú',
      'brand': 'VISA',
      'color': '#2E9E6B',
      'closingDay': 10,
      'dueDay': 3,
    });
    expect(find.text('Cartão salvo.'), findsOneWidget);
  });
}
