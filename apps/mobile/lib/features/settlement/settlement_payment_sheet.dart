import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import 'settlement_cubit.dart';

class SettlementPaymentSheet extends StatefulWidget {
  const SettlementPaymentSheet({required this.settlement, super.key});

  final Settlement settlement;

  static Future<void> open(
    BuildContext context, {
    required SettlementCubit cubit,
    required Settlement settlement,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: SettlementPaymentSheet(settlement: settlement),
      ),
    );
  }

  @override
  State<SettlementPaymentSheet> createState() => _SettlementPaymentSheetState();
}

class _SettlementPaymentSheetState extends State<SettlementPaymentSheet> {
  late String _payerId =
      widget.settlement.debtor?.id ?? widget.settlement.people.first.id;
  late int? _cents = widget.settlement.owedCents > 0
      ? widget.settlement.owedCents
      : null;
  Date _date = DateTime.now().toDate();
  final _note = TextEditingController();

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
      helpText: 'Data do acerto',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  Future<void> _save() async {
    final cents = _cents;
    if (cents == null || cents <= 0) return;
    final cubit = context.read<SettlementCubit>();
    final note = _note.text.trim();
    final saved = await cubit.addPayment(
      SettlementPaymentRequest(
        (b) => b
          ..payerId = _payerId
          ..amountCents = cents
          ..month = cubit.state.month.toApi()
          ..settledOn = _date
          ..note = note.isEmpty ? null : note,
      ),
    );
    if (saved && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settlement = widget.settlement;
    final state = context.watch<SettlementCubit>().state;
    final receiver = settlement.people.firstWhere((p) => p.id != _payerId);
    final debtor = settlement.debtor;
    final creditor = settlement.creditor;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Registrar acerto',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              state.month.label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.textSecondary),
            ),
            const SizedBox(height: SpendlySpacing.md),
            if (state.message != null) ...[
              FormAlert(state.message!),
              const SizedBox(height: SpendlySpacing.md),
            ],
            if (settlement.owedCents > 0 && debtor != null && creditor != null)
              Padding(
                padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                child: Text(
                  'Sugerimos o saldo atual: ${debtor.name} deve '
                  '${formatBrl(settlement.owedCents)} a ${creditor.name}.',
                ),
              ),
            SpendlySelectField<String>(
              label: 'Quem pagou',
              options: [
                for (final person in settlement.people)
                  SelectOption(value: person.id, label: person.name),
              ],
              value: _payerId,
              onChanged: (id) => setState(() => _payerId = id),
            ),
            const SizedBox(height: SpendlySpacing.md),
            SpendlySelectField<String>(
              label: 'Quem recebeu',
              options: [SelectOption(value: receiver.id, label: receiver.name)],
              value: receiver.id,
              onChanged: null,
              enabled: false,
            ),
            const SizedBox(height: SpendlySpacing.md),
            MoneyField(
              label: 'Valor',
              initialCents: _cents,
              onChanged: (cents) => setState(() => _cents = cents),
            ),
            const SizedBox(height: SpendlySpacing.sm),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_outlined),
              label: Text('Data: ${formatDate(_date)}'),
            ),
            const SizedBox(height: SpendlySpacing.md),
            SpendlyTextField(
              label: 'Observação (opcional)',
              controller: _note,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: SpendlySpacing.lg),
            Row(
              children: [
                Expanded(
                  child: SpendlyButton.secondary(
                    label: 'Cancelar',
                    onPressed: state.busy
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: SpendlySpacing.md),
                Expanded(
                  flex: 2,
                  child: SpendlyButton(
                    label: 'Salvar acerto',
                    loading: state.busy,
                    onPressed: (_cents ?? 0) > 0 ? _save : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
