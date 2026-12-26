import 'bank.dart';
import 'bank_notification.dart';
import 'purchase_draft.dart';

class PurchaseParser {
  const PurchaseParser();

  static final _amount = RegExp(r'R\$\s*(\d{1,3}(?:\.\d{3})*|\d+),(\d{2})');
  static final _merchant = RegExp(
    r'\bem\s+(.+?)(?=\s*(?:[,.;\n]|\sno\sdia\s|\spara\s|\sfinal\s|\scart[ãa]o\s|$))',
    caseSensitive: false,
  );
  static final _pixRecipient = RegExp(
    r'\bpara\s+(.+?)(?=\s*(?:[,.;\n]|$))',
    caseSensitive: false,
  );
  static final _day = RegExp(
    r'no dia (\d{1,2})/(\d{1,2})',
    caseSensitive: false,
  );
  static final _pending = RegExp(r'\s*\*\s*PENDING\b', caseSensitive: false);
  static final _lastDigits = RegExp(
    r'(?:final|cart[ãa]o)\s*\D{0,12}?(\d{4})\b',
    caseSensitive: false,
  );
  static final _purchaseHint = RegExp(
    r'compra|pagamento|d[ée]bito|cr[ée]dito|aprovad|pix enviado|voc[êe] enviou',
    caseSensitive: false,
  );
  static final _pixReceivedTitle = RegExp(
    r'^\s*pix recebido',
    caseSensitive: false,
  );
  static final _pixReceivedText = RegExp(
    r'^\s*voc[êe] recebeu\b',
    caseSensitive: false,
  );
  static final _pixSender = RegExp(
    r'\brecebeu\s+(?:um\s+pix\s+)?de\s+(.+?)(?=\s*(?:[,.;\n]|\sCPF\s|\sCNPJ\s|$))',
    caseSensitive: false,
  );
  static final _notAnIncome = RegExp(
    r'estorn|reembols|devolv|cashback',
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
    if (_isPixReceived(notification) && !_notAnIncome.hasMatch(body)) {
      return _parseIncome(notification, bank);
    }
    if (!_purchaseHint.hasMatch(body) || _notAnExpense.hasMatch(body)) {
      return null;
    }
    final amountCents =
        _parseAmount(notification.text) ?? _parseAmount(notification.title);
    if (amountCents == null || amountCents <= 0) {
      return null;
    }
    final withoutAmount = notification.text.replaceAll(_amount, '');
    final isPix = RegExp('pix', caseSensitive: false).hasMatch(body);
    final rawName = (isPix ? _pixRecipient : _merchant)
        .firstMatch(withoutAmount)
        ?.group(1);
    final name = rawName == null ? null : _cleanName(rawName);
    return PurchaseDraft(
      id:
          '${notification.packageName}:'
          '${notification.postedAt.millisecondsSinceEpoch}:'
          '${notification.text.length}',
      bank: bank,
      description: name == null || name.isEmpty
          ? (isPix ? 'Pix ${bank.label}' : 'Compra ${bank.label}')
          : (isPix ? 'Pix para $name' : name),
      amountCents: amountCents,
      date: _purchaseDate(notification),
      cardLastDigits: _lastDigits.firstMatch(body)?.group(1),
      paymentMethod: isPix ? 'PIX' : _paymentMethod(body),
    );
  }

  bool _isPixReceived(BankNotification notification) {
    if (_pixReceivedTitle.hasMatch(notification.title)) {
      return true;
    }
    return _pixReceivedText.hasMatch(notification.text) &&
        RegExp(r'\bpix\b', caseSensitive: false).hasMatch(notification.title);
  }

  PurchaseDraft? _parseIncome(BankNotification notification, Bank bank) {
    final amountCents =
        _parseAmount(notification.text) ?? _parseAmount(notification.title);
    if (amountCents == null || amountCents <= 0) {
      return null;
    }
    final rawName = _pixSender
        .firstMatch(
          notification.text
              .replaceAll(_amount, '')
              .replaceAll(RegExp(r'\bde\s+(?=de\b)', caseSensitive: false), ''),
        )
        ?.group(1);
    final name = rawName == null ? null : _cleanName(rawName);
    return PurchaseDraft(
      id:
          '${notification.packageName}:'
          '${notification.postedAt.millisecondsSinceEpoch}:'
          '${notification.text.length}',
      bank: bank,
      description: name == null || name.isEmpty
          ? 'Pix recebido ${bank.label}'
          : 'Pix de $name',
      amountCents: amountCents,
      date: _purchaseDate(notification),
      paymentMethod: 'PIX',
      isIncome: true,
    );
  }

  String? _paymentMethod(String body) {
    if (RegExp(r'cr[ée]dito', caseSensitive: false).hasMatch(body)) {
      return 'CREDIT';
    }
    if (RegExp(r'd[ée]bito', caseSensitive: false).hasMatch(body)) {
      return 'DEBIT';
    }
    return null;
  }

  String _cleanName(String raw) {
    final words = <String>[];
    for (final word
        in raw.replaceAll(_pending, '').trim().split(RegExp(r'\s+'))) {
      if (words.isEmpty || words.last.toLowerCase() != word.toLowerCase()) {
        words.add(word);
      }
    }
    return words.join(' ');
  }

  DateTime _purchaseDate(BankNotification notification) {
    final posted = notification.postedAt;
    final today = DateTime(posted.year, posted.month, posted.day);
    final match = _day.firstMatch(notification.text);
    if (match == null) {
      return today;
    }
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    var date = DateTime(posted.year, month, day);
    if (date.month != month || date.isAfter(today)) {
      date = DateTime(posted.year - 1, month, day);
    }
    return date.month == month ? date : today;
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
