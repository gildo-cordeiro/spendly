/// Mês de referência (ano e mês), no formato `YYYY-MM` do contrato da API.
class ReferenceMonth implements Comparable<ReferenceMonth> {
  const ReferenceMonth(this.year, this.month)
    : assert(month >= 1 && month <= 12);

  factory ReferenceMonth.fromDate(DateTime date) =>
      ReferenceMonth(date.year, date.month);

  factory ReferenceMonth.parse(String value) {
    final match = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$').firstMatch(value);
    if (match == null) {
      throw FormatException('Mês de referência inválido', value);
    }
    return ReferenceMonth(int.parse(match[1]!), int.parse(match[2]!));
  }

  static ReferenceMonth? tryParse(String? value) {
    if (value == null) {
      return null;
    }
    try {
      return ReferenceMonth.parse(value);
    } on FormatException {
      return null;
    }
  }

  final int year;
  final int month;

  static const _names = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  ReferenceMonth get next => month == 12
      ? ReferenceMonth(year + 1, 1)
      : ReferenceMonth(year, month + 1);

  ReferenceMonth get previous => month == 1
      ? ReferenceMonth(year - 1, 12)
      : ReferenceMonth(year, month - 1);

  static const _shortNames = [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'maio',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];

  /// Nome para exibição, ex.: "Dezembro de 2026".
  String get label => '${_names[month - 1]} de $year';

  /// Nome curto para espaços estreitos, ex.: "dez. 2026".
  String get shortLabel => '${_shortNames[month - 1]} $year';

  String toApi() => '$year-${month.toString().padLeft(2, '0')}';

  @override
  int compareTo(ReferenceMonth other) => year != other.year
      ? year.compareTo(other.year)
      : month.compareTo(other.month);

  @override
  bool operator ==(Object other) =>
      other is ReferenceMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => toApi();
}
