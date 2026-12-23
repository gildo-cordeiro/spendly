import 'package:material_ui/material_ui.dart';

import '../../core/date/reference_month.dart';
import '../theme/spendly_spacing.dart';
import 'month_picker.dart';

/// Campo opcional com o último mês em que uma despesa ou receita fixa se repete.
class RecurringUntilField extends StatelessWidget {
  const RecurringUntilField({
    required this.value,
    required this.min,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final ReferenceMonth? value;
  final ReferenceMonth min;
  final ValueChanged<ReferenceMonth?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<ReferenceMonth>(
      context: context,
      builder: (_) => _UntilDialog(initial: value ?? min, min: min),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return InkWell(
      onTap: enabled ? () => _pick(context) : null,
      borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Repetir até (opcional)',
          suffixIcon: current == null
              ? const Icon(Icons.calendar_month_outlined)
              : IconButton(
                  tooltip: 'Remover data limite',
                  icon: const Icon(Icons.close),
                  onPressed: enabled ? () => onChanged(null) : null,
                ),
        ),
        child: Text(current?.shortLabel ?? 'Sem data limite'),
      ),
    );
  }
}

class _UntilDialog extends StatefulWidget {
  const _UntilDialog({required this.initial, required this.min});

  final ReferenceMonth initial;
  final ReferenceMonth min;

  @override
  State<_UntilDialog> createState() => _UntilDialogState();
}

class _UntilDialogState extends State<_UntilDialog> {
  late ReferenceMonth _month = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Última cobrança'),
      content: MonthPicker(
        value: _month,
        min: widget.min,
        expand: true,
        onChanged: (month) => setState(() => _month = month),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_month),
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
