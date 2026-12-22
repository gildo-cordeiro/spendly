import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/notification_import_store.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';

void main() {
  late PreferencesNotificationImportStore store;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = PreferencesNotificationImportStore(SharedPreferencesAsync());
  });

  test('começa vazio', () async {
    expect(await store.readBanks(), isEmpty);
    expect(await store.readPending(), isEmpty);
    expect(await store.readSeenIds(), isEmpty);
  });

  test('guarda e lê bancos e rascunhos', () async {
    final draft = PurchaseDraft(
      id: 'a',
      bank: Bank.itau,
      description: 'Loja Teste',
      amountCents: 600,
      date: DateTime(2026, 12, 20),
      cardLastDigits: '0000',
      paymentMethod: 'CREDIT',
    );
    await store.writeBanks({Bank.itau, Bank.nubank});
    await store.writePending([draft]);

    expect(await store.readBanks(), {Bank.itau, Bank.nubank});
    expect(await store.readPending(), [draft]);
  });
}
