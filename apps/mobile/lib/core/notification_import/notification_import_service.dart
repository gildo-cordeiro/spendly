import 'dart:async';

import 'bank.dart';
import 'bank_notification.dart';
import 'notification_import_store.dart';
import 'notification_source.dart';
import 'purchase_draft.dart';
import 'purchase_parser.dart';

class NotificationImportService {
  NotificationImportService({
    required this._source,
    required this._store,
    this._parser = const PurchaseParser(),
    this._onPendingChanged,
  });

  static const _maxSeen = 300;
  static const _pollInterval = Duration(seconds: 15);

  final NotificationSource _source;
  final NotificationImportStore _store;
  final PurchaseParser _parser;
  final void Function(int count)? _onPendingChanged;
  final _updates = StreamController<void>.broadcast();
  Timer? _timer;
  Future<void> _queue = Future.value();

  Stream<void> get updates => _updates.stream;

  Future<bool> hasPermission() => _source.hasPermission();

  Future<bool> requestPermission() => _source.requestPermission();

  Future<Set<Bank>> banks() => _store.readBanks();

  Future<List<PurchaseDraft>> pending() => _store.readPending();

  Future<void> setBanks(Set<Bank> banks) async {
    await _store.writeBanks(banks);
    await start();
  }

  Future<void> start() async {
    final banks = await _store.readBanks();
    final permitted = await _source.hasPermission();
    _onPendingChanged?.call((await _store.readPending()).length);
    _timer?.cancel();
    _timer = null;
    if (banks.isEmpty || !permitted) {
      return;
    }
    await _source.setPackages({for (final bank in banks) bank.packageName});
    _timer = Timer.periodic(_pollInterval, (_) => unawaited(refresh()));
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final notifications = await _source.drain();
      await _enqueue(notifications);
    } on Object {
      return;
    }
  }

  Future<void> dismiss(String id) => _enqueueTask(() async {
    final pending = await _store.readPending();
    final remaining = [
      for (final draft in pending)
        if (draft.id != id) draft,
    ];
    await _store.writePending(remaining);
    _onPendingChanged?.call(remaining.length);
    _updates.add(null);
  });

  Future<void> dispose() async {
    _timer?.cancel();
    await _updates.close();
  }

  Future<void> _enqueue(List<BankNotification> notifications) {
    return _enqueueTask(() => _ingest(notifications));
  }

  Future<void> _enqueueTask(Future<void> Function() task) {
    return _queue = _queue.then((_) => task()).catchError((_) {});
  }

  Future<void> _ingest(List<BankNotification> notifications) async {
    final banks = await _store.readBanks();
    final pending = await _store.readPending();
    final seen = await _store.readSeenIds();
    final added = <PurchaseDraft>[];
    for (final notification in notifications) {
      final draft = _parser.parse(notification);
      if (draft == null ||
          !banks.contains(draft.bank) ||
          seen.contains(draft.id) ||
          added.any((item) => item.id == draft.id)) {
        continue;
      }
      added.add(draft);
    }
    if (added.isEmpty) {
      return;
    }
    await _store.writePending([...pending, ...added]);
    _onPendingChanged?.call(pending.length + added.length);
    final allSeen = [...seen, ...added.map((draft) => draft.id)];
    await _store.writeSeenIds(
      allSeen.length > _maxSeen
          ? allSeen.sublist(allSeen.length - _maxSeen)
          : allSeen,
    );
    _updates.add(null);
  }
}
