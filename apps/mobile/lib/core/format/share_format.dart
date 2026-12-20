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
