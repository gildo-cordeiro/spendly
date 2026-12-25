import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/features/installments/installment_schedule_page.dart';

import '../../support/fake_api.dart';

const route = 'GET /v1/installments/schedule';

void main() {
  late FakeApi api;
  late ExpenseRepository repository;

  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const InstallmentSchedulePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra o total do mês, o que acaba e uma lista só', (
    tester,
  ) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    expect(find.text('Fevereiro de 2027'), findsOneWidget);
    expect(find.text('2 acabam · março cai para R\$ 0,00'), findsOneWidget);
    expect(find.text('Celular'), findsOneWidget);
    expect(find.text('Cadeira'), findsOneWidget);
    expect(find.text('Todas as compras parceladas'), findsNothing);
  });

  testWidgets('escolher um cartão mostra só as parcelas dele', (tester) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.bySemanticsLabel('Nubank: R\$ 200,00'));
    await tester.pumpAndSettle();

    expect(find.text('Nubank · Fevereiro de 2027'), findsOneWidget);
    expect(find.text('1 acaba · março cai para R\$ 0,00'), findsOneWidget);
    expect(find.text('Celular'), findsOneWidget);
    expect(find.text('Cadeira'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Sem cartão: R\$ 50,00'));
    await tester.pumpAndSettle();

    expect(find.text('Cadeira'), findsOneWidget);
    expect(find.text('Celular'), findsNothing);
  });

  testWidgets('tocar em outro mês mostra as parcelas dele', (tester) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.bySemanticsLabel('Janeiro de 2027: R\$ 350,00'));
    await tester.pumpAndSettle();

    expect(find.text('Janeiro de 2027'), findsOneWidget);
    expect(find.text('Nenhuma compra acaba neste mês'), findsOneWidget);
  });

  testWidgets('mês sem parcelas avisa que nada vence', (tester) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.bySemanticsLabel('Março de 2027: R\$ 0,00'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma parcela vence neste mês.'), findsOneWidget);
  });

  testWidgets('tocar na compra abre o detalhe sem perder a lista', (
    tester,
  ) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.text('Celular'));
    await tester.pumpAndSettle();

    expect(find.text('Falta pagar'), findsOneWidget);
    expect(find.text('R\$ 400,00'), findsOneWidget);
    expect(find.text('Última parcela'), findsOneWidget);
    expect(find.text('Cadeira'), findsOneWidget);
  });

  testWidgets('sem compras parceladas mostra o aviso', (tester) async {
    api.on(
      route,
      (_) => (
        200,
        installmentScheduleJson(
          months: [scheduleMonthJson(month: '2027-01')],
          purchases: [],
        ),
      ),
    );
    await pumpPage(tester);

    expect(find.text('Nenhuma compra parcelada em aberto.'), findsOneWidget);
  });

  testWidgets('trocar o período pede de novo à API', (tester) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.text('Tudo'));
    await tester.pumpAndSettle();

    expect(api.requestsTo(route), hasLength(2));
    expect(
      api.requestsTo(route).last.queryParameters,
      isNot(contains('months')),
    );
  });
}
