/// Formata uma participação em pontos-base: 1250 vira "12,5%".
String formatShare(int basisPoints) {
  final whole = basisPoints ~/ 100;
  final fraction = basisPoints % 100;
  if (fraction == 0) {
    return '$whole%';
  }
  final decimals = fraction
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
  return '$whole,$decimals%';
}

/// Variação sobre o mês anterior em pontos-base: 2000 vira "▲ 20%" e -3500 vira "▼ 35%".
String formatChange(int basisPoints) {
  if (basisPoints == 0) {
    return '= 0%';
  }
  return '${basisPoints > 0 ? '▲' : '▼'} ${formatShare(basisPoints.abs())}';
}
