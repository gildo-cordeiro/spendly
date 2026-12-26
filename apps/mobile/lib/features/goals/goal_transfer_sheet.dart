import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';

class GoalTransfer {
  const GoalTransfer(this.cents, this.date, this.note);

  final int cents;
  final Date date;
  final String? note;
}

class GoalTransferSheet extends StatefulWidget {
  const GoalTransferSheet({
    required this.goal,
    required this.withdrawal,
    super.key,
  });

  final Goal goal;
  final bool withdrawal;

  static Future<GoalTransfer?> show(
    BuildContext context, {
    required Goal goal,
    required bool withdrawal,
  }) {
    return showModalBottomSheet<GoalTransfer>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: GoalTransferSheet(goal: goal, withdrawal: withdrawal),
      ),
    );
  }

  @override
  State<GoalTransferSheet> createState() => _GoalTransferSheetState();
}

class _GoalTransferSheetState extends State<GoalTransferSheet> {
  final _note = TextEditingController();
  int? _cents;
  Date _date = DateTime.now().toDate();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: widget.withdrawal ? 'Data da retirada' : 'Data do aporte',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cents = _cents;
    final withdrawal = widget.withdrawal;
    final valid =
        cents != null &&
        cents > 0 &&
        (!withdrawal || cents <= widget.goal.savedCents);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + SpendlySpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            withdrawal
                ? 'Retirar de ${widget.goal.name}'
                : 'Guardar em ${widget.goal.name}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            withdrawal
                ? 'É uma transferência: o valor volta para o saldo do mês e '
                      'não conta como receita. Guardado: '
                      '${formatBrl(widget.goal.savedCents)}.'
                : 'É uma transferência: o valor sai do saldo do mês e não '
                      'conta como despesa.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: SpendlySpacing.md),
          MoneyField(
            label: withdrawal ? 'Valor a retirar' : 'Valor a guardar',
            onChanged: (value) => setState(() => _cents = value),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_outlined),
            label: Text('Data: ${formatDate(_date)}'),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          SpendlyTextField(label: 'Motivo (opcional)', controller: _note),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(
            label: withdrawal ? 'Retirar' : 'Guardar',
            expand: true,
            onPressed: valid
                ? () {
                    final note = _note.text.trim();
                    Navigator.of(context).pop(
                      GoalTransfer(cents, _date, note.isEmpty ? null : note),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
