import 'dart:ui' show Color;

import 'package:spendly_api/spendly_api.dart';

const cardBrandLabels = {
  'VISA': 'Visa',
  'MASTERCARD': 'Mastercard',
  'ELO': 'Elo',
  'AMEX': 'American Express',
  'HIPERCARD': 'Hipercard',
  'OTHER': 'Outra',
};

String cardLabel(Card card) => card.lastDigits == null
    ? card.name
    : '${card.name} •••• ${card.lastDigits}';

Color? cardColor(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}
