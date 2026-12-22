import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'bank.dart';
import 'purchase_draft.dart';

abstract interface class NotificationImportStore {
  Future<Set<Bank>> readBanks();

  Future<void> writeBanks(Set<Bank> banks);

  Future<List<PurchaseDraft>> readPending();

  Future<void> writePending(List<PurchaseDraft> pending);

  Future<List<String>> readSeenIds();

  Future<void> writeSeenIds(List<String> ids);
}

class PreferencesNotificationImportStore implements NotificationImportStore {
  PreferencesNotificationImportStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _banksKey = 'spendly.notification_import.banks';
  static const _pendingKey = 'spendly.notification_import.pending';
  static const _seenKey = 'spendly.notification_import.seen';

  final SharedPreferencesAsync _preferences;

  @override
  Future<Set<Bank>> readBanks() async {
    final names = await _preferences.getStringList(_banksKey) ?? const [];
    final byName = Bank.values.asNameMap();
    return {
      for (final name in names)
        if (byName[name] != null) byName[name]!,
    };
  }

  @override
  Future<void> writeBanks(Set<Bank> banks) {
    return _preferences.setStringList(_banksKey, [
      for (final bank in banks) bank.name,
    ]);
  }

  @override
  Future<List<PurchaseDraft>> readPending() async {
    final raw = await _preferences.getString(_pendingKey);
    if (raw == null) {
      return const [];
    }
    try {
      return [
        for (final item in jsonDecode(raw) as List<Object?>)
          PurchaseDraft.fromJson(item! as Map<String, Object?>),
      ];
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> writePending(List<PurchaseDraft> pending) {
    return _preferences.setString(
      _pendingKey,
      jsonEncode([for (final draft in pending) draft.toJson()]),
    );
  }

  @override
  Future<List<String>> readSeenIds() async {
    return await _preferences.getStringList(_seenKey) ?? const [];
  }

  @override
  Future<void> writeSeenIds(List<String> ids) {
    return _preferences.setStringList(_seenKey, ids);
  }
}
