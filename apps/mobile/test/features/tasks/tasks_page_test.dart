import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/expenses/category_picker.dart';
import 'package:spendly/features/expenses/expense_form_page.dart';
import 'package:spendly/features/tasks/tasks_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/expenses/daily';
const categories = 'GET /v1/categories';
const create = 'POST /v1/expenses';
const expenseId = 'e0000000-0000-4000-8000-000000000001';
const update = 'PUT /v1/expenses/$expenseId';
const remove = 'DELETE /v1/expenses/$expenseId';
const move = 'POST /v1/expenses/$expenseId/move';
const cards = 'GET /v1/cards';

final sheetScrollable = find.descendant(
  of: find.byType(BottomSheet),
  matching: find.byType(Scrollable),
);

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
    api.on(categories, (_) => (200, [categoryJson()]));
  });

  Future<void> pumpTasks(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: TasksPage(now: () => DateTime(2026, 12, 10, 9)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('lista a parcela de hoje com total, tipo e forma de pagamento', (
    tester,
  ) async {
    final expense = expenseJson(
      description: 'Geladeira',
      amountCents: 300000,
      installmentCount: 3,
      paymentMethod: 'CREDIT',
      installments: [
        installmentJson(amountCents: 100000, dueDate: '2026-11-10'),
        installmentJson(number: 2, amountCents: 100000),
        installmentJson(number: 3, amountCents: 100000, dueDate: '2027-01-10'),
      ],
    );
    api.on(list, (_) => (200, [monthlyExpenseJson(expense, installment: 2)]));

    await pumpTasks(tester);

    expect(find.text('Geladeira'), findsOneWidget);
    expect(find.text('R\$ 1.000,00'), findsOneWidget);
    expect(find.text('Parcela 2/3'), findsOneWidget);
    expect(find.text('de R\$ 3.000,00'), findsOneWidget);
    expect(find.text('Alimentação · Crédito'), findsOneWidget);
    expect(find.text('Vence hoje'), findsNothing);
    expect(find.text('Hoje, 10/12/2026'), findsOneWidget);
  });

  testWidgets('setas navegam pelos dias e Voltar para hoje retorna', (
    tester,
  ) async {
    api.on(list, (_) => (200, <Object>[]));
    await pumpTasks(tester);
    expect(find.text('Voltar para hoje'), findsNothing);

    await tester.tap(find.byTooltip('Dia anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Ontem, 09/12/2026'), findsOneWidget);
    expect(find.text('Nenhuma despesa em 09/12/2026.'), findsOneWidget);

    await tester.tap(find.byTooltip('Próximo dia'));
    await tester.tap(find.byTooltip('Próximo dia'));
    await tester.pumpAndSettle();
    expect(find.text('Amanhã, 11/12/2026'), findsOneWidget);

    await tester.tap(find.text('Voltar para hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Hoje, 10/12/2026'), findsOneWidget);
    expect(
      api.requestsTo(list).map((r) => r.queryParameters['date']),
      contains('2026-12-09'),
    );
  });

  testWidgets('o + abre o formulário no dia que está na tela', (tester) async {
    api.on(list, (_) => (200, <Object>[]));
    await pumpTasks(tester);
    await tester.tap(find.byTooltip('Dia anterior'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ExpenseFormPage),
        matching: find.text('09/12/2026'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('deslizar de lado troca o dia', (tester) async {
    api.on(list, (_) => (200, <Object>[]));
    await pumpTasks(tester);

    await tester.fling(find.byType(Scaffold).last, const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Ontem, 09/12/2026'), findsOneWidget);

    await tester.fling(find.byType(Scaffold).last, const Offset(-300, 0), 1000);
    await tester.fling(find.byType(Scaffold).last, const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Amanhã, 11/12/2026'), findsOneWidget);
  });

  testWidgets('ao voltar do segundo plano num novo dia busca o novo dia', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 31, 23, 50);
    api.on(list, (_) => (200, <Object>[]));
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: TasksPage(now: () => now),
        ),
      ),
    );
    await tester.pumpAndSettle();

    now = DateTime(2027, 1, 1, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(api.requestsTo(list).map((r) => r.queryParameters['date']), [
      '2026-12-31',
      '2027-01-01',
    ]);
    expect(find.textContaining('para hoje, 01/01/2027'), findsOneWidget);
  });

  testWidgets(
    'despesa comprada hoje que vence em outro dia mostra o vencimento',
    (tester) async {
      api.on(
        list,
        (_) => (
          200,
          [
            monthlyExpenseJson(
              expenseJson(
                description: 'Conta de luz',
                installments: [installmentJson(dueDate: '2027-01-10')],
              ),
            ),
          ],
        ),
      );

      await pumpTasks(tester);

      expect(find.text('Conta de luz'), findsOneWidget);
      expect(find.text('Comprada hoje · vence 10/01'), findsOneWidget);
      expect(api.requestsTo(list).single.queryParameters['date'], '2026-12-10');
    },
  );

  testWidgets('despesa comprada antes que vence hoje mostra Vence hoje', (
    tester,
  ) async {
    api.on(
      list,
      (_) => (
        200,
        [
          monthlyExpenseJson(
            expenseJson(
              description: 'Internet',
              date: '2026-12-01',
              installments: [installmentJson(dueDate: '2026-12-10')],
            ),
          ),
        ],
      ),
    );

    await pumpTasks(tester);

    expect(find.text('Vence hoje'), findsOneWidget);
    expect(find.text('Alimentação · Pix · compra 01/12'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });

  group('fatura do cartão', () {
    const invoices = 'GET /v1/cards/invoices';
    const pay =
        'POST /v1/cards/d0000000-0000-4000-8000-000000000001/invoices/2026-12/pay';

    Map<String, Object?> purchase(String id, String name, int cents) =>
        monthlyExpenseJson(
          expenseJson(
            id: id,
            description: name,
            amountCents: cents,
            paymentMethod: 'CREDIT',
            date: '2026-11-30',
            card: cardJson(),
            installments: [
              installmentJson(amountCents: cents, dueDate: '2026-12-10'),
            ],
          ),
        );

    setUp(() {
      api.on(
        list,
        (_) => (
          200,
          [
            purchase('e0000000-0000-4000-8000-000000000011', 'Mercado', 8240),
            purchase('e0000000-0000-4000-8000-000000000012', 'Farmácia', 4790),
            monthlyExpenseJson(
              expenseJson(
                description: 'Aluguel',
                id: 'e0000000-0000-4000-8000-000000000013',
              ),
            ),
            monthlyExpenseJson(
              expenseJson(
                description: 'Padaria',
                id: 'e0000000-0000-4000-8000-000000000014',
                paymentMethod: 'CREDIT',
                card: cardJson(),
                installments: [installmentJson(dueDate: '2027-01-10')],
              ),
            ),
          ],
        ),
      );
      api.on(
        invoices,
        (_) => (
          200,
          [
            {
              'cardId': 'd0000000-0000-4000-8000-000000000001',
              'month': '2026-12',
              'dueDate': '2026-12-10',
              'amountCents': 13030,
              'paid': false,
            },
          ],
        ),
      );
    });

    testWidgets('junta as compras que vencem no dia numa linha só', (
      tester,
    ) async {
      await pumpTasks(tester);

      expect(find.text('Fatura Nubank'), findsOneWidget);
      expect(find.textContaining('130,30'), findsOneWidget);
      expect(find.text('•••• 1234 · 2 compras'), findsOneWidget);
      expect(find.text('Mercado'), findsNothing);
      expect(find.text('Aluguel'), findsOneWidget);
      expect(find.text('Padaria'), findsOneWidget);
      expect(find.text('3 itens'), findsOneWidget);
    });

    testWidgets('tocar mostra as compras e paga a fatura inteira', (
      tester,
    ) async {
      api.on(
        pay,
        (_) => (
          200,
          {
            'cardId': 'd0000000-0000-4000-8000-000000000001',
            'month': '2026-12',
            'installmentCount': 2,
          },
        ),
      );
      await pumpTasks(tester);

      await tester.tap(find.text('Fatura Nubank'));
      await tester.pumpAndSettle();
      expect(find.text('Mercado'), findsOneWidget);
      expect(find.text('Farmácia'), findsOneWidget);

      await tester.tap(find.text('Pagar fatura'));
      await tester.pumpAndSettle();
      expect(find.text('Marcar a fatura como paga?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Pagar fatura'));
      await tester.pumpAndSettle();

      expect(api.requestsTo(pay), hasLength(1));
      expect(find.textContaining('marcada como paga'), findsOneWidget);
    });

    testWidgets('sem a lista de faturas mostra cada compra', (tester) async {
      api.on(invoices, (_) => (500, {'title': 'Erro'}));

      await pumpTasks(tester);

      expect(find.text('Mercado'), findsOneWidget);
      expect(find.text('Fatura Nubank'), findsNothing);
    });
  });

  testWidgets('sem despesas hoje mostra o estado vazio', (tester) async {
    api.on(list, (_) => (200, <Object>[]));

    await pumpTasks(tester);

    expect(
      find.textContaining('Nenhuma despesa para hoje, 10/12/2026'),
      findsOneWidget,
    );
  });

  testWidgets('erro de rede oferece tentar de novo', (tester) async {
    api.offline(list);
    await pumpTasks(tester);
    expect(find.textContaining('Sem conexão'), findsOneWidget);

    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('valida os campos obrigatórios antes de enviar', (tester) async {
    api.on(list, (_) => (200, <Object>[]));
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    expect(find.text('Informe a descrição.'), findsOneWidget);
    expect(find.text('Informe um valor maior que zero.'), findsOneWidget);
    expect(find.text('Escolha a categoria.'), findsOneWidget);
    expect(find.text('Escolha a forma de pagamento.'), findsOneWidget);
    expect(api.requestsTo(create), isEmpty);
  });

  testWidgets('registra uma despesa e recarrega a lista', (tester) async {
    var created = false;
    api.on(
      list,
      (_) => (200, [if (created) monthlyExpenseJson(expenseJson())]),
    );
    api.on(create, (_) {
      created = true;
      return (201, expenseJson());
    });
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ExpenseFormPage),
        matching: find.text('10/12/2026'),
      ),
      findsOneWidget,
    );

    await tester.enterText(field('Descrição'), 'Mercado');
    await tester.enterText(field('Valor total'), '12990');
    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();
    expect(find.text('NECESSIDADES'), findsOneWidget);
    await tester.tap(find.text('Alimentação'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryPickerSheet), findsNothing);
    expect(find.text('Alimentação'), findsOneWidget);
    await tester.tap(find.text('Pix'));
    await tester.pump();
    await tester.enterText(field('Observação (opcional)'), '  Feira do mês ');
    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    final body = api.requestsTo(create).single.data as Map<String, dynamic>;
    expect(body, {
      'note': 'Feira do mês',
      'amountCents': 12990,
      'categoryId': 'c0000000-0000-4000-8000-000000000001',
      'date': '2026-12-10',
      'description': 'Mercado',
      'installmentCount': 1,
      'paymentMethod': 'PIX',
      'recurring': false,
    });
    expect(find.text('Despesa salva.'), findsOneWidget);
    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('marca a despesa como fixa e manda à vista', (tester) async {
    api.on(list, (_) => (200, <Object>[]));
    api.on(create, (_) => (201, expenseJson()));
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Descrição'), 'Aluguel');
    await tester.enterText(field('Valor total'), '150000');
    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pix'));
    await tester.pump();
    await tester.ensureVisible(find.text('Despesa fixa'));
    await tester.tap(find.text('Despesa fixa'));
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    final body = api.requestsTo(create).single.data as Map<String, dynamic>;
    expect(body['recurring'], isTrue);
    expect(body['installmentCount'], 1);
  });

  testWidgets('pergunta se o valor é da parcela e manda a parcela atual', (
    tester,
  ) async {
    api.on(list, (_) => (200, <Object>[]));
    api.on(create, (_) => (201, expenseJson()));
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Descrição'), 'Sofá');
    await tester.tap(find.byType(CategoryPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pix'));
    await tester.pump();
    expect(find.text('Parcela atual'), findsNothing);

    await tester.ensureVisible(find.text('À vista'));
    await tester.tap(find.text('À vista'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('10x'),
      100,
      scrollable: sheetScrollable,
    );
    await tester.tap(find.text('10x'));
    await tester.pumpAndSettle();
    expect(find.text('Parcela atual'), findsOneWidget);

    await tester.ensureVisible(find.text('Valor da parcela'));
    await tester.tap(find.text('Valor da parcela'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Valor da parcela'), '100000');

    await tester.ensureVisible(find.text('Parcela atual'));
    await tester.tap(find.text('Parcela atual'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('8'),
      100,
      scrollable: sheetScrollable,
    );
    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    expect(find.text('Data da parcela atual'), findsOneWidget);

    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    final body = api.requestsTo(create).single.data as Map<String, dynamic>;
    expect(body['amountCents'], 100000);
    expect(body['installmentCount'], 10);
    expect(body['firstInstallmentNumber'], 8);
    expect(body['amountType'], 'INSTALLMENT');
  });

  testWidgets('abre os detalhes e edita a despesa', (tester) async {
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    api.on(update, (_) => (200, expenseJson(description: 'Feira')));
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 129,90 à vista'), findsOneWidget);
    expect(find.text('Gildo Cordeiro'), findsOneWidget);

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar despesa'), findsOneWidget);

    await tester.enterText(field('Descrição'), 'Feira');
    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    final body = api.requestsTo(update).single.data as Map<String, dynamic>;
    expect(body['description'], 'Feira');
    expect(body['amountCents'], 12990);
    expect(body['paymentMethod'], 'PIX');
  });

  testWidgets('exclui depois de confirmar', (tester) async {
    var deleted = false;
    api.on(
      list,
      (_) => (200, [if (!deleted) monthlyExpenseJson(expenseJson())]),
    );
    api.on(remove, (_) {
      deleted = true;
      return (204, null);
    });
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir despesa?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(remove), hasLength(1));
    expect(find.text('Despesa excluída.'), findsOneWidget);
    expect(find.textContaining('Nenhuma despesa'), findsOneWidget);
  });

  testWidgets('mostra o erro da API quando não dá para excluir', (
    tester,
  ) async {
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    api.on(
      remove,
      (_) => (
        409,
        problem(
          409,
          'EXPENSE_HAS_PAID_INSTALLMENTS',
          'A despesa tem parcelas pagas.',
        ),
      ),
    );
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('A despesa tem parcelas pagas.'), findsOneWidget);
    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('com parcela paga trava valor, data e parcelas na edição', (
    tester,
  ) async {
    final expense = expenseJson(
      installmentCount: 2,
      installments: [
        installmentJson(amountCents: 6495, paid: true),
        installmentJson(number: 2, amountCents: 6495, dueDate: '2027-01-10'),
      ],
    );
    api.on(list, (_) => (200, [monthlyExpenseJson(expense)]));
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('tem parcelas pagas'), findsOneWidget);
    final amount = tester.widget<TextFormField>(field('Valor total'));
    expect(amount.enabled, isFalse);
  });

  testWidgets('sem categorias não deixa salvar e oferece tentar de novo', (
    tester,
  ) async {
    api.on(list, (_) => (200, <Object>[]));
    api.offline(categories);
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Descrição'), 'Mercado');
    await tester.enterText(field('Valor total'), '12990');
    await tester.tap(find.text('Pix'));
    await tester.ensureVisible(find.text('Salvar despesa'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(api.requestsTo(create), isEmpty);

    api.on(categories, (_) => (200, [categoryJson()]));
    await tester.ensureVisible(find.text('Tentar de novo'));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryPickerField), findsOneWidget);
  });

  testWidgets('não estoura o formulário numa tela de 320dp', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));

    await pumpTasks(tester);
    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('move a despesa para o outro perfil pelos detalhes', (
    tester,
  ) async {
    repository.coupleAvailable = true;
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    api.on(move, (_) => (200, expenseJson()));
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mover para o Casal'));
    await tester.tap(find.text('Mover para o Casal'));
    await tester.pumpAndSettle();
    expect(find.text('Mover para o Casal?'), findsOneWidget);
    await tester.tap(find.text('Mover'));
    await tester.pumpAndSettle();

    final body = api.requestsTo(move).single.data as Map<String, dynamic>;
    expect(body, {'targetProfile': 'COUPLE'});
    expect(find.text('Despesa movida para o Casal.'), findsOneWidget);
  });

  testWidgets('sem conta compartilhada não oferece mover a despesa', (
    tester,
  ) async {
    api.on(list, (_) => (200, [monthlyExpenseJson(expenseJson())]));
    await pumpTasks(tester);

    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Mover para'), findsNothing);
  });

  testWidgets('o formulário avisa em que perfil a despesa será salva', (
    tester,
  ) async {
    repository.coupleAvailable = true;
    api.on(list, (_) => (200, <Object>[]));
    await pumpTasks(tester);

    await tester.tap(find.byTooltip('Adicionar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesa'));
    await tester.pumpAndSettle();

    expect(find.text('Será salva no perfil Pessoal'), findsOneWidget);
  });
}
