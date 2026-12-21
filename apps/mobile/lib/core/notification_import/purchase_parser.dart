import 'bank.dart';
import 'bank_notification.dart';
import 'purchase_draft.dart';

class PurchaseParser {
  const PurchaseParser();

  static final _amount = RegExp(r'R\$\s*(\d{1,3}(?:\.\d{3})*|\d+),(\d{2})');
  static final _merchant = RegExp(
    r'\bem\s+(.+?)(?=\s*(?:[,.;\n]|\sfinal\s|\scart[ãa]o\s|$))',
    caseSensitive: false,
  );
  static final _lastDigits = RegExp(
    r'(?:final|cart[ãa]o)\s*\D{0,12}?(\d{4})\b',
    caseSensitive: false,
  );
  static final _purchaseHint = RegExp(
    r'compra|pagamento|d[ée]bito|cr[ée]dito|aprovad',
    caseSensitive: false,
  );
  static final _notAnExpense = RegExp(
    r'recebeu|recebid|estorn|reembols|dep[óo]sito|cashback|transfer[êe]ncia recebida',
    caseSensitive: false,
  );

  PurchaseDraft? parse(BankNotification notification) {
    final bank = Bank.fromPackage(notification.packageName);
    if (bank == null) {
      return null;
    }
    final body = '${notification.title}\n${notification.text}';
    if (!_purchaseHint.hasMatch(body) || _notAnExpense.hasMatch(body)) {
      return null;
    }
    final amountCents =
        _parseAmount(notification.text) ?? _parseAmount(notification.title);
    if (amountCents == null || amountCents <= 0) {
      return null;
    }
    final merchant = _merchant
        .firstMatch(notification.text.replaceAll(_amount, ''))
        ?.group(1)
        ?.trim();
    return PurchaseDraft(
      id:
          '${notification.packageName}:'
          '${notification.postedAt.millisecondsSinceEpoch}:'
          '${notification.text.length}',
      bank: bank,
      description: merchant == null || merchant.isEmpty
          ? 'Compra ${bank.label}'
          : merchant,
      amountCents: amountCents,
      date: DateTime(
        notification.postedAt.year,
        notification.postedAt.month,
        notification.postedAt.day,
      ),
      cardLastDigits: _lastDigits.firstMatch(body)?.group(1),
    );
  }

  int? _parseAmount(String text) {
    final match = _amount.firstMatch(text);
    if (match == null) {
      return null;
    }
    final reais = int.parse(match.group(1)!.replaceAll('.', ''));
    return reais * 100 + int.parse(match.group(2)!);
  }
}
