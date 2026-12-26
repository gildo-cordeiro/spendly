import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/app/ui/spendly_button.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/goals/goals_page.dart';

import '../../support/fake_api.dart';

const list = 'GET /v1/goals';
const goalId = 'a0000000-0000-4000-8000-000000000001';
const detail = 'GET /v1/goals/$goalId';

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
            goalJson(),
            goalJson(
              id: 'a0000000-0000-4000-8000-000000000002',
              name: 'Reserva antiga',
              targetCents: 50000,
              savedCents: 10000,
              progressBasisPoints: 2000,
              archived: true,
            ),
          ],
        ),
      )
      ..on(detail, (_) => (200, goalDetailJson()));
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const GoalsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra o progresso da API e separa as arquivadas', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Viagem'), findsOneWidget);
    expect(find.text('R\$ 250,00 de R\$ 1.000,00 (25%)'), findsOneWidget);
    expect(find.text('Faltam R\$ 750,00'), findsOneWidget);
    expect(find.text('Arquivadas'), findsOneWidget);
    expect(find.text('Reserva antiga'), findsOneWidget);
    expect(
      api.requestsTo(list).single.queryParameters['includeArchived'],
      true,
    );
  });

  testWidgets('sem metas convida a criar a primeira', (tester) async {
    api.on(list, (_) => (200, <Object?>[]));
    await pumpPage(tester);

    expect(
      find.text('Nenhuma meta ainda. Que tal criar a primeira?'),
      findsOneWidget,
    );
  });

  testWidgets('cria uma meta em centavos e recarrega a lista', (tester) async {
    api.on('POST /v1/goals', (_) => (201, goalDetailJson()));
    await pumpPage(tester);

    await tester.tap(find.text('Nova meta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Casa');
    await tester.enterText(find.byType(TextFormField).at(1), '500000');
    await tester.tap(find.text('Salvar meta'));
    await tester.pumpAndSettle();

    final body = api.requestsTo('POST /v1/goals').single.data;
    expect(body, containsPair('name', 'Casa'));
    expect(body, containsPair('targetCents', 500000));
    expect(find.text('Meta criada.'), findsOneWidget);
    expect(api.requestsTo(list), hasLength(2));
  });

  testWidgets('abre a meta e guarda dinheiro', (tester) async {
    api.on(
      'POST /v1/goals/$goalId/contributions',
      (_) => (201, goalDetailJson()),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();
    expect(find.text('Movimentações'), findsOneWidget);
    expect(find.textContaining('Gildo Cordeiro'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '5000');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    final body = api
        .requestsTo('POST /v1/goals/$goalId/contributions')
        .single
        .data;
    expect(body, containsPair('amountCents', 5000));
    expect(
      find.text('Valor guardado. O saldo do mês foi reduzido.'),
      findsOneWidget,
    );
  });

  testWidgets('guarda e retira direto do cartão da lista', (tester) async {
    api
      ..on(
        'POST /v1/goals/$goalId/contributions',
        (_) => (201, goalDetailJson()),
      )
      ..on(
        'POST /v1/goals/$goalId/withdrawals',
        (_) => (201, goalDetailJson()),
      );
    await pumpPage(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Guardar').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor a guardar'),
      '5000',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(
      api.requestsTo('POST /v1/goals/$goalId/contributions').single.data,
      containsPair('amountCents', 5000),
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Retirar').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor a retirar'),
      '8000',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Retirar'));
    await tester.pumpAndSettle();
    expect(
      api.requestsTo('POST /v1/goals/$goalId/withdrawals').single.data,
      containsPair('amountCents', 8000),
    );
  });

  testWidgets('guarda na meta mesmo com nada guardado ainda', (tester) async {
    api
      ..on(
        list,
        (_) => (200, [goalJson(savedCents: 0, progressBasisPoints: 0)]),
      )
      ..on(
        'POST /v1/goals/$goalId/contributions',
        (_) => (201, goalDetailJson()),
      );
    await pumpPage(tester);

    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Retirar'),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Guardar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor a guardar'),
      '5000',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(
      api.requestsTo('POST /v1/goals/$goalId/contributions'),
      hasLength(1),
    );
  });

  testWidgets('retira dinheiro da meta com motivo', (tester) async {
    api.on(
      'POST /v1/goals/$goalId/withdrawals',
      (_) => (201, goalDetailJson()),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Retirar').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valor a retirar'),
      '8000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Motivo (opcional)'),
      'Conserto do carro',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Retirar'));
    await tester.pumpAndSettle();

    final body = api
        .requestsTo('POST /v1/goals/$goalId/withdrawals')
        .single
        .data;
    expect(body, containsPair('amountCents', 8000));
    expect(body, containsPair('note', 'Conserto do carro'));
    expect(
      find.text('Valor retirado. O saldo do mês aumentou.'),
      findsOneWidget,
    );
  });

  testWidgets('mostra a cobertura da reserva de emergência', (tester) async {
    api.on(
      list,
      (_) => (
        200,
        [
          goalJson(
            name: 'Reserva de emergência',
            targetCents: 2200002,
            savedCents: 1254000,
            progressBasisPoints: 5700,
            emergencyReserve: true,
            reserveTargetMonths: 6,
            monthlyEssentialCents: 366667,
            coverageMonthsHundredths: 342,
          ),
        ],
      ),
    );
    await pumpPage(tester);

    expect(find.textContaining('Cobre 3,4 meses'), findsOneWidget);
  });

  testWidgets('cria a reserva de emergência com 6 meses', (tester) async {
    api.on('POST /v1/goals', (_) => (201, goalDetailJson()));
    await pumpPage(tester);

    await tester.tap(find.text('Nova meta'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Reserva');
    await tester.tap(find.text('Esta é a reserva de emergência'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar meta'));
    await tester.pumpAndSettle();

    final body = api.requestsTo('POST /v1/goals').single.data;
    expect(body, containsPair('emergencyReserve', true));
    expect(body, containsPair('reserveTargetMonths', 6));
  });

  testWidgets('remove uma movimentação', (tester) async {
    const contributionId = 'b0000000-0000-4000-8000-000000000001';
    api.on(
      'DELETE /v1/goals/$goalId/contributions/$contributionId',
      (_) => (200, goalDetailJson(contributions: [])),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover movimentação de R\$ 250,00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma movimentação ainda.'), findsOneWidget);
  });

  testWidgets('etiqueta cada movimentação como depósito, retirada ou '
      'rendimento', (tester) async {
    api.on(
      detail,
      (_) => (
        200,
        goalDetailJson(
          contributions: [
            contributionJson(
              id: 'b0000000-0000-4000-8000-000000000003',
              amountCents: 29472,
              kind: 'YIELD',
            ),
            contributionJson(
              id: 'b0000000-0000-4000-8000-000000000002',
              amountCents: -8000,
            ),
            contributionJson(),
          ],
        ),
      ),
    );
    await pumpPage(tester);

    await tester.tap(find.text('Viagem'));
    await tester.pumpAndSettle();

    expect(find.text('Rendimento'), findsOneWidget);
    expect(find.text('Retirada'), findsOneWidget);
    expect(find.text('Depósito'), findsOneWidget);
    expect(find.text('R\$ 80,00'), findsOneWidget);
  });

  group('rendimento da reserva', () {
    final reserve = goalJson(
      name: 'Reserva',
      emergencyReserve: true,
      reserveTargetMonths: 6,
      cdiPercent: 100,
      savedCents: 603991,
      progressBasisPoints: 2131,
      yieldEstimate: yieldEstimateJson(),
    );

    setUp(() {
      api
        ..on(list, (_) => (200, [reserve]))
        ..on(detail, (_) => (200, goalDetailJson(goal: reserve)));
    });

    testWidgets('mostra a linha discreta na lista e os detalhes na meta', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.textContaining('Rendimento estimado'), findsOneWidget);
      expect(find.text('Detalhes'), findsNothing);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detalhes'));
      await tester.pumpAndSettle();

      expect(find.text('Rendimento da reserva'), findsOneWidget);
      expect(find.text('R\$ 64,70'), findsOneWidget);
      expect(find.text('− R\$ 14,56'), findsOneWidget);
      expect(find.textContaining('13,65% ao ano'), findsOneWidget);
    });

    testWidgets('ajusta ao saldo real do banco', (tester) async {
      api.on(
        'POST /v1/goals/$goalId/yield-adjustments',
        (_) => (201, goalDetailJson(goal: reserve)),
      );
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detalhes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajustar ao saldo real'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Saldo no banco hoje'),
        '608130',
      );
      await tester.pump();
      expect(find.text('+ R\$ 41,39'), findsOneWidget);
      await tester.tap(find.text('Confirmar ajuste'));
      await tester.pumpAndSettle();

      final body = api
          .requestsTo('POST /v1/goals/$goalId/yield-adjustments')
          .single
          .data;
      expect(body, containsPair('balanceCents', 608130));
      expect(find.text('Reserva ajustada ao saldo do banco.'), findsOneWidget);
    });

    testWidgets('ajuste para menos explica e saldo igual não confirma', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detalhes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajustar ao saldo real'));
      await tester.pumpAndSettle();
      final field = find.widgetWithText(TextFormField, 'Saldo no banco hoje');
      await tester.enterText(field, '600000');
      await tester.pump();
      expect(
        find.text('A reserva diminui e o saldo do mês não muda.'),
        findsOneWidget,
      );
      await tester.enterText(field, '603991');
      await tester.pump();
      expect(find.textContaining('não há o que ajustar'), findsOneWidget);
      final confirm = tester.widget<SpendlyButton>(
        find.widgetWithText(SpendlyButton, 'Confirmar ajuste'),
      );
      expect(confirm.onPressed, isNull);
    });

    testWidgets('rendimento automático pode ser conferido com o banco', (
      tester,
    ) async {
      api.on(
        detail,
        (_) => (
          200,
          goalDetailJson(
            goal: reserve,
            contributions: [
              contributionJson(
                amountCents: 5830,
                date: '2026-12-31',
                kind: 'YIELD',
                automatic: true,
              ),
            ],
          ),
        ),
      );
      api.on(
        'POST /v1/goals/$goalId/yield-adjustments',
        (_) => (201, goalDetailJson(goal: reserve)),
      );
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      expect(find.text('Automático'), findsOneWidget);
      await tester.tap(find.text('Conferir com o banco'));
      await tester.pumpAndSettle();
      expect(find.text('Conferir rendimento de dezembro'), findsOneWidget);
      expect(find.text('+ R\$ 58,30'), findsOneWidget);
      await tester.tap(find.text('Está certo'));
      await tester.pumpAndSettle();

      expect(
        api.requestsTo('POST /v1/goals/$goalId/yield-adjustments'),
        isEmpty,
      );
    });

    testWidgets('corrige o rendimento automático pelo saldo do banco', (
      tester,
    ) async {
      api.on(
        detail,
        (_) => (
          200,
          goalDetailJson(
            goal: reserve,
            contributions: [
              contributionJson(
                amountCents: 5830,
                date: '2026-12-31',
                kind: 'YIELD',
                automatic: true,
              ),
            ],
          ),
        ),
      );
      api.on(
        'POST /v1/goals/$goalId/yield-adjustments',
        (_) => (201, goalDetailJson(goal: reserve)),
      );
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remover movimentação de R\$ 58,30'), findsNothing);
      await tester.tap(find.text('Conferir com o banco'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Saldo no banco hoje'),
        '600000',
      );
      await tester.pump();
      await tester.tap(find.text('Corrigir para o saldo do banco'));
      await tester.pumpAndSettle();

      expect(
        api.requestsTo('POST /v1/goals/$goalId/yield-adjustments').single.data,
        containsPair('balanceCents', 600000),
      );
    });

    testWidgets('salva o percentual do CDI da caixinha', (tester) async {
      api.on(
        'PUT /v1/goals/$goalId',
        (_) => (200, goalDetailJson(goal: reserve)),
      );
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detalhes'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'Quanto do CDI a caixinha rende (%)',
        ),
        '90',
      );
      await tester.pump();
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(
        api.requestsTo('PUT /v1/goals/$goalId').single.data,
        containsPair('cdiPercent', 90),
      );
    });

    testWidgets('marca um depósito como rendimento', (tester) async {
      const contributionId = 'b0000000-0000-4000-8000-000000000001';
      const route = 'PUT /v1/goals/$goalId/contributions/$contributionId/kind';
      api.on(route, (_) => (200, goalDetailJson(goal: reserve)));
      await pumpPage(tester);

      await tester.tap(find.text('Reserva'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Marcar R\$ 250,00 como rendimento'));
      await tester.pumpAndSettle();
      expect(find.text('Marcar como rendimento?'), findsOneWidget);
      await tester.tap(find.text('Marcar'));
      await tester.pumpAndSettle();

      expect(api.requestsTo(route).single.data, containsPair('kind', 'YIELD'));
    });
  });

  testWidgets('mostra o erro quando a lista não carrega', (tester) async {
    api.offline(list);
    await pumpPage(tester);

    expect(find.textContaining('Sem conexão'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });
}
