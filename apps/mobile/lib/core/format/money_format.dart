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
