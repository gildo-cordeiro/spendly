import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/notification_import/bank.dart';
import 'package:spendly/core/notification_import/bank_notification.dart';
import 'package:spendly/core/notification_import/notification_import_service.dart';
import 'package:spendly/core/notification_import/notification_import_store.dart';
import 'package:spendly/core/notification_import/notification_source.dart';
import 'package:spendly/core/notification_import/purchase_draft.dart';

class FakeSource implements NotificationSource {
  bool permitted = true;
  Set<String> packages = {};
  List<BankNotification> queue = [];

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<bool> requestPermission() async => permitted;

  @override
  Future<void> setPackages(Set<String> packageNames) async =>
      packages = packageNames;

  @override
  Future<List<BankNotification>> drain() async {
    final items = queue;
    queue = [];
    return items;
  }
}

class MemoryStore implements NotificationImportStore {
  Set<Bank> banks = {};
  List<PurchaseDraft> pending = [];
  List<String> seen = [];

  @override
  Future<Set<Bank>> readBanks() async => banks;

  @override
  Future<void> writeBanks(Set<Bank> banks) async => this.banks = banks;

  @override
  Future<List<PurchaseDraft>> readPending() async => pending;

  @override
  Future<void> writePending(List<PurchaseDraft> pending) async =>
      this.pending = pending;

  @override
  Future<List<String>> readSeenIds() async => seen;

  @override
  Future<void> writeSeenIds(List<String> ids) async => seen = ids;
}

BankNotification purchase(int minute, {String package = 'com.nu.production'}) {
  return BankNotification(
    packageName: package,
    title: 'Compra no débito aprovada',
    text: 'Compra de R\$ 17,00 em ACADEMIA CEMI',
    postedAt: DateTime(2026, 12, 21, 18, minute),
  );
}

Future<void> settle() async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakeSource source;
  late MemoryStore store;
  late NotificationImportService service;

  setUp(() {
    source = FakeSource();
    store = MemoryStore()..banks = {Bank.nubank};
    service = NotificationImportService(source: source, store: store);
  });

  tearDown(() => service.dispose());

  test('importa o que o serviço nativo guardou e define os pacotes', () async {
    source.queue = [purchase(1)];
    await service.start();
    await settle();

    expect(source.packages, {'com.nu.production'});
    expect((await service.pending()).single.amountCents, 1700);
  });

  test('não duplica a mesma notificação', () async {
    source.queue = [purchase(1), purchase(1)];
    await service.start();
    await settle();
    source.queue = [purchase(1)];
    await service.refresh();
    await settle();

    expect(await service.pending(), hasLength(1));
  });

  test('compras iguais em horários diferentes ficam separadas', () async {
    source.queue = [purchase(1), purchase(2)];
    await service.start();
    await settle();

    expect(await service.pending(), hasLength(2));
  });

  test('descartada não volta na próxima leitura', () async {
    source.queue = [purchase(1)];
    await service.start();
    await settle();
    await service.dismiss((await service.pending()).single.id);
    source.queue = [purchase(1)];
    await service.refresh();
    await settle();

    expect(await service.pending(), isEmpty);
  });

  test('avisa a quantidade para revisar ao chegar e ao descartar', () async {
    final counts = <int>[];
    service = NotificationImportService(
      source: source,
      store: store,
      onPendingChanged: counts.add,
    );
    source.queue = [purchase(1), purchase(2)];
    await service.start();
    await settle();
    await service.dismiss((await service.pending()).first.id);

    expect(counts, [0, 2, 1]);
  });

  test('ignora bancos desligados e não lê sem permissão', () async {
    source.queue = [purchase(1, package: 'com.itau')];
    await service.start();
    await settle();
    expect(await service.pending(), isEmpty);

    source.permitted = false;
    source.queue = [purchase(2)];
    await service.start();
    await settle();
    expect(source.queue, isNotEmpty);
    expect(await service.pending(), isEmpty);
  });
}
