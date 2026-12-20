/// Converte "50", "12,5" ou "12.5" (até 2 casas) em pontos-base; nulo se o texto não for um percentual.
int? parsePercentBasisPoints(String text) {
  final match = RegExp(r'^(\d{1,3})(?:[,.](\d{1,2}))?$')
      .firstMatch(text.trim());
  if (match == null) {
    return null;
  }
  final whole = int.parse(match[1]!);
  final fraction = int.parse((match[2] ?? '').padRight(2, '0'));
  return whole * 100 + fraction;
}

/// Texto de um percentual para o campo: 5000 vira "50" e 1250 vira "12,5".
String percentFieldText(int basisPoints) {
  final whole = basisPoints ~/ 100;
  final fraction = basisPoints % 100;
  if (fraction == 0) {
    return '$whole';
  }
  final decimals = fraction
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
  return '$whole,$decimals';
}
