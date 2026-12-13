import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/money_format.dart';
import 'spendly_text_field.dart';

/// Campo de valor em reais. O usuário digita só números e o valor é tratado em
/// centavos: digitar 1, 2, 3, 4 mostra "12,34" e informa 1234.
class MoneyField extends StatefulWidget {
  const MoneyField({
    required this.label,
    required this.onChanged,
    this.initialCents,
    this.validator,
    this.errorText,
    this.enabled = true,
    super.key,
  }) : assert(initialCents == null || initialCents >= 0);

  final String label;
  final ValueChanged<int?> onChanged;

  /// Valor inicial, lido só quando o campo é criado.
  final int? initialCents;
  final FormFieldValidator<int?>? validator;
  final String? errorText;
  final bool enabled;

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCents;
    _controller = TextEditingController(
      text: initial == null ? '' : formatCents(initial),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    return SpendlyTextField(
      label: widget.label,
      controller: _controller,
      hint: '0,00',
      prefixText: 'R\$ ',
      errorText: widget.errorText,
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      inputFormatters: [CentsInputFormatter()],
      onChanged: (text) => widget.onChanged(CentsInputFormatter.parse(text)),
      validator: validator == null
          ? null
          : (text) => validator(CentsInputFormatter.parse(text ?? '')),
    );
  }
}

/// Mantém só dígitos e formata como centavos ("123456" vira "1.234,56").
class CentsInputFormatter extends TextInputFormatter {
  /// Até R$ 999.999.999,99, dentro do limite seguro de inteiros em qualquer plataforma.
  static const maxDigits = 11;

  static int? parse(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? null : int.parse(digits);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) {
      return oldValue;
    }
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }
    final text = formatCents(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
