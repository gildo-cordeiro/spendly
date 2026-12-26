import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/notification_import_service.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';
import 'package:spendly/features/notification_import/pending_income_drafts.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/notification_import/notification_import_service_test.dart';

PurchaseDraft draft(String id, {required bool income, required DateTime date}) {
  return PurchaseDraft(
    id: id,
    bank: Bank.itau,
    description: income ? 'Pix de Maria Exemplo' : 'Mercado Exemplo',
    amountCents: 15500,
    date: date,
    isIncome: income,
  );
}

void main() {
  testWidgets('mostra só Pix recebido do dia aberto', (tester) async {
    final store = MemoryStore()
      ..pending = [
        draft('a', income: true, date: DateTime(2026, 12, 26)),
        draft('b', income: false, date: DateTime(2026, 12, 26)),
        draft('c', income: true, date: DateTime(2026, 12, 25)),
      ];
    final service = NotificationImportService(
      source: FakeSource(),
      store: store,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PendingIncomeDrafts(
            service: service,
            day: DateTime(2026, 12, 26).toDate(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pix de Maria Exemplo'), findsOneWidget);
    expect(find.text('Mercado Exemplo'), findsNothing);
    expect(find.text('Para revisar'), findsOneWidget);
  });
}
