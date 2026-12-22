import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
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
          home: const CardsPage(),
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
    expect(
      find.text('Mastercard · fecha dia 25 · vence dia 5'),
      findsOneWidget,
    );
    expect(find.text('Arquivados (1)'), findsOneWidget);
    expect(find.text('Inter'), findsNothing);
  });

  testWidgets('arquiva um cartão e avisa', (tester) async {
    api.on(
      'POST /v1/cards/$nubankId/archive',
      (_) => (200, cardJson(archived: true)),
    );
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Arquivar Nubank'));
    await tester.pumpAndSettle();

    expect(
      find.text('Cartão arquivado. As compras dele continuam no histórico.'),
      findsOneWidget,
    );
    expect(api.requestsTo('POST /v1/cards/$nubankId/archive'), hasLength(1));
  });

  testWidgets('marca a fatura do mês como paga', (tester) async {
    final month = ReferenceMonth.fromDate(DateTime.now());
    api.on(
      'POST /v1/cards/$nubankId/invoices/${month.toApi()}/pay',
      (_) => (
        200,
        {
          'cardId': nubankId,
          'month': month.toApi(),
          'installmentCount': 2,
        },
      ),
    );
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Pagar fatura Nubank'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, month.label),
        matching: find.text('Pagar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Fatura de ${month.label} do cartão Nubank marcada como paga.'),
      findsOneWidget,
    );
  });

  testWidgets('desfaz o pagamento da fatura do mês', (tester) async {
    final month = ReferenceMonth.fromDate(DateTime.now());
    api.on(
      'POST /v1/cards/$nubankId/invoices/${month.toApi()}/unpay',
      (_) => (
        200,
        {
          'cardId': nubankId,
          'month': month.toApi(),
          'installmentCount': 2,
        },
      ),
    );
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Pagar fatura Nubank'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, month.label),
        matching: find.text('Desfazer'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pagamento da fatura de ${month.label} do cartão Nubank desfeito.'),
      findsOneWidget,
    );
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
