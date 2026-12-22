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
