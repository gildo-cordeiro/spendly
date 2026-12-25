import 'dart:async';

import 'package:flutter/services.dart';

enum QuickEntryKind { expense, income }

abstract interface class QuickEntrySource {
  /// Dispara quando o app já aberto recebe um toque no widget ou no atalho.
  Stream<void> get opens;

  /// Devolve e esvazia o lançamento pedido pelo widget ou pelo atalho.
  Future<QuickEntryKind?> consume();
}

class AndroidQuickEntrySource implements QuickEntrySource {
  AndroidQuickEntrySource() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') _opens.add(null);
    });
  }

  static const _channel = MethodChannel('app.spendly/quick_entry');

  final _opens = StreamController<void>.broadcast();

  @override
  Stream<void> get opens => _opens.stream;

  @override
  Future<QuickEntryKind?> consume() async {
    try {
      return switch (await _channel.invokeMethod<String>('consume')) {
        'expense' => QuickEntryKind.expense,
        'income' => QuickEntryKind.income,
        _ => null,
      };
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
