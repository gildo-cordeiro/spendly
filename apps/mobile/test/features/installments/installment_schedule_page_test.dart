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

  testWidgets('mostra o alívio do mês seguinte e as compras que acabam', (
    tester,
  ) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    expect(find.text('Em Março de 2027 você paga'), findsOneWidget);
    expect(find.text('R\$ 200,00 a menos'), findsOneWidget);
    expect(find.text('Acabam neste mês · 1 compra'), findsOneWidget);
    expect(find.text('Todas as compras parceladas'), findsOneWidget);
    expect(find.text('falta R\$ 400,00'), findsOneWidget);
  });

  testWidgets('tocar em outro mês mostra as parcelas dele', (tester) async {
    api.on(route, (_) => (200, installmentScheduleJson()));
    await pumpPage(tester);

    await tester.tap(find.bySemanticsLabel('Janeiro de 2027: R\$ 300,00'));
    await tester.pumpAndSettle();

    expect(find.text('Continuam · 1 compra'), findsOneWidget);
    expect(find.text('Parcelas de Janeiro de 2027'), findsOneWidget);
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
