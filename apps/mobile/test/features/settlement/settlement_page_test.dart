import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/date/reference_month.dart';
import 'package:spendly/core/shared_account/shared_account_repository.dart';
import 'package:spendly/features/settlement/settlement_page.dart';

import '../../support/fake_api.dart';

const gildoId = 'u0000000-0000-4000-8000-000000000001';
const alexId = 'u0000000-0000-4000-8000-000000000002';
const settlementRoute = 'GET /v1/shared-account/settlement';
const settingsRoute = 'PUT /v1/shared-account/settlement/settings';
const paymentsRoute = 'POST /v1/shared-account/settlement/payments';

Map<String, Object?> person(String id, String name) => {'id': id, 'name': name};

Map<String, Object?> settlementJson({bool enabled = true}) => {
  'month': '2026-12',
  'enabled': enabled,
  'rule': {'mode': 'EQUAL'},
  'members': enabled
      ? [
          {
            'person': person(gildoId, 'Gildo Cordeiro'),
            'paidCents': 230000,
            'shareBasisPoints': 5000,
            'shareCents': 188750,
            'settledCents': 0,
            'balanceCents': 41250,
          },
          {
            'person': person(alexId, 'Alex Souza'),
            'paidCents': 147500,
            'shareBasisPoints': 5000,
            'shareCents': 188750,
            'settledCents': 0,
            'balanceCents': -41250,
          },
        ]
      : <Object>[],
  'totalCents': 377500,
  'owedCents': 41250,
  'debtor': person(alexId, 'Alex Souza'),
  'creditor': person(gildoId, 'Gildo Cordeiro'),
  'expenses': enabled
      ? [
          {
            'expenseId': 'e0000000-0000-4000-8000-000000000001',
            'date': '2026-12-01',
            'description': 'Aluguel',
            'categoryName': 'Moradia',
            'amountCents': 110200,
            'paidBy': person(gildoId, 'Gildo Cordeiro'),
          },
        ]
      : <Object>[],
  'payments': [
    {
      'id': 'p0000000-0000-4000-8000-000000000001',
      'payer': person(alexId, 'Alex Souza'),
      'receiver': person(gildoId, 'Gildo Cordeiro'),
      'amountCents': 18000,
      'month': '2026-11',
      'settledOn': '2026-12-03',
      'note': 'Acerto de novembro',
    },
  ],
  'people': [person(gildoId, 'Gildo Cordeiro'), person(alexId, 'Alex Souza')],
};

Map<Object?, Object?> sentBody(FakeApi api, String route) {
  final body = api.requestsTo(route).single.data;
  return jsonDecode(body is String ? body : jsonEncode(body))
      as Map<Object?, Object?>;
}

void main() {
  late FakeApi api;
  late SharedAccountRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = SharedAccountRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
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
          home: const SettlementPage(month: ReferenceMonth(2026, 12)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra quem deve quanto a quem e o histórico de acertos', (
    tester,
  ) async {
    api.on(settlementRoute, (_) => (200, settlementJson()));

    await pumpPage(tester);

    expect(
      find.text('Alex Souza deve R\$ 412,50 a Gildo Cordeiro'),
      findsOneWidget,
    );
    expect(find.text('A receber R\$ 412,50'), findsOneWidget);
    expect(find.text('A pagar R\$ 412,50'), findsOneWidget);
    expect(find.text('Aluguel'), findsOneWidget);
    expect(find.text('Histórico de acertos'), findsOneWidget);
    expect(find.textContaining('Acerto de novembro'), findsOneWidget);
  });

  testWidgets('registra o acerto sugerido pelo saldo', (tester) async {
    api
      ..on(settlementRoute, (_) => (200, settlementJson()))
      ..on(paymentsRoute, (_) => (204, null));

    await pumpPage(tester);
    await tester.tap(find.text('Registrar acerto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar acerto'));
    await tester.pumpAndSettle();

    final sent = sentBody(api, paymentsRoute);
    expect(sent['payerId'], alexId);
    expect(sent['amountCents'], 41250);
    expect(sent['month'], '2026-12');
    expect(find.text('Acerto registrado.'), findsOneWidget);
  });

  testWidgets('desligado oferece ligar e esconde os saldos', (tester) async {
    api.on(settlementRoute, (_) => (200, settlementJson(enabled: false)));

    await pumpPage(tester);

    expect(find.text('O acerto de contas está desligado.'), findsOneWidget);
    expect(find.text('Ligar o acerto'), findsOneWidget);
    expect(find.text('Registrar acerto'), findsNothing);
  });

  testWidgets('desliga o acerto pela configuração', (tester) async {
    api
      ..on(settlementRoute, (_) => (200, settlementJson()))
      ..on(settingsRoute, (_) => (204, null));

    await pumpPage(tester);
    await tester.tap(find.byTooltip('Configurar acerto'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    final sent = sentBody(api, settingsRoute);
    expect(sent['enabled'], false);
    expect(sent.containsKey('split'), false);
  });
}
