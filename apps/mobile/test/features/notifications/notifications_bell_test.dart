import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/expenses/expense_repository.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/bank_notification.dart';
import 'package:spendly/core/notification_import/notification_import_service.dart';
import 'package:spendly/core/notification_import/notification_import_store.dart';
import 'package:spendly/core/notification_import/notification_source.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';
import 'package:spendly/features/notification_import/notification_import_page.dart';
import 'package:spendly/features/notifications/notifications_bell.dart';
import 'package:spendly/features/notifications/notifications_page.dart';

import '../../support/fake_api.dart';

class _Source implements NotificationSource {
  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> setPackages(Set<String> packageNames) async {}

  @override
  Future<List<BankNotification>> drain() async => [];
}

class _Store implements NotificationImportStore {
  _Store(this.pending);

  List<PurchaseDraft> pending;

  @override
  Future<Set<Bank>> readBanks() async => {};

  @override
  Future<void> writeBanks(Set<Bank> banks) async {}

  @override
  Future<List<PurchaseDraft>> readPending() async => pending;

  @override
  Future<void> writePending(List<PurchaseDraft> pending) async =>
      this.pending = pending;

  @override
  Future<List<String>> readSeenIds() async => [];

  @override
  Future<void> writeSeenIds(List<String> ids) async {}
}

PurchaseDraft _draft(String id) => PurchaseDraft(
  id: id,
  bank: Bank.values.first,
  description: 'ACADEMIA CEMI',
  amountCents: 1700,
  date: DateTime(2026, 12, 21),
);

final _today = DateTime(2026, 12, 10, 9);

late ExpenseRepository repository;
late FakeApi api;

Future<void> _pump(
  WidgetTester tester, {
  List<PurchaseDraft> pending = const [],
  List<Map<String, Object?>> daily = const [],
}) async {
  api.on('GET /v1/expenses/daily', (_) => (200, daily));
  final service = NotificationImportService(
    source: _Source(),
    store: _Store(pending),
  );
  await tester.pumpWidget(
    RepositoryProvider.value(
      value: repository,
      child: MaterialApp(
        theme: SpendlyTheme.light(),
        home: Scaffold(
          appBar: AppBar(
            actions: [NotificationsBell(service: service, now: () => _today)],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    api = FakeApi();
    repository = ExpenseRepository(await signedInRepository(api));
  });

  testWidgets('sem avisos mostra o sino sem contagem', (tester) async {
    await _pump(tester);

    expect(find.text('0'), findsNothing);
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('Nada novo por aqui.'), findsOneWidget);
  });

  testWidgets('mostra a contagem e abre a revisão ao tocar', (tester) async {
    await _pump(tester, pending: [_draft('a'), _draft('b')]);

    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
    expect(
      find.text('2 compras lidas das notificações do banco'),
      findsOneWidget,
    );

    await tester.tap(find.text('Para revisar'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationImportPage), findsOneWidget);
  });

  testWidgets('lista o que vence hoje e abre a despesa ao tocar', (
    tester,
  ) async {
    await _pump(
      tester,
      daily: [
        monthlyExpenseJson(expenseJson(date: '2026-12-10')),
        monthlyExpenseJson(
          expenseJson(
            id: 'e0000000-0000-4000-8000-000000000002',
            description: 'Já paga',
            installments: [installmentJson(dueDate: '2026-12-10', paid: true)],
          ),
        ),
      ],
    );

    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Vence hoje: Mercado'), findsOneWidget);
    expect(find.textContaining('Já paga'), findsNothing);

    await tester.tap(find.text('Vence hoje: Mercado'));
    await tester.pumpAndSettle();

    expect(find.text('Editar'), findsOneWidget);
  });
}
