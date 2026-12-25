/// Formata centavos no padrão brasileiro, sem o símbolo: 123456 vira "1.234,56".
String formatCents(int cents) {
  final negative = cents < 0;
  final absolute = cents.abs();
  final reais = (absolute ~/ 100).toString();
  final centavos = (absolute % 100).toString().padLeft(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < reais.length; i++) {
    if (i > 0 && (reais.length - i) % 3 == 0) {
      grouped.write('.');
    }
    grouped.write(reais[i]);
  }
  return '${negative ? '-' : ''}$grouped,$centavos';
}

/// Formata centavos como moeda: 123456 vira "R$ 1.234,56".
String formatBrl(int cents) =>
    cents < 0 ? '-R\$ ${formatCents(-cents)}' : 'R\$ ${formatCents(cents)}';

/// Formata pontos-base como porcentagem: 5000 vira "50%" e 3333 vira "33,33%".
String formatBasisPoints(int basisPoints) {
  final whole = basisPoints ~/ 100;
  final fraction = basisPoints % 100;
  if (fraction == 0) return '$whole%';
  final digits = fraction
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
  return '$whole,$digits%';
}
