import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';

const _maxDays = 4;

class SalaryDaysPage extends StatefulWidget {
  const SalaryDaysPage({super.key});

  static Future<void> open(BuildContext context) {
    final repository = context.read<ExpenseRepository>();
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RepositoryProvider.value(
          value: repository,
          child: const SalaryDaysPage(),
        ),
      ),
    );
  }

  @override
  State<SalaryDaysPage> createState() => _SalaryDaysPageState();
}

class _SalaryDaysPageState extends State<SalaryDaysPage> {
  SalaryDays? _state;
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final state = await context.read<ExpenseRepository>().salaryDays();
      if (mounted) setState(() => _state = state);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    }
  }

  Future<void> _save(List<int> days) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final state = await context.read<ExpenseRepository>().setSalaryDays(days);
      if (mounted) setState(() => _state = state);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(List<int> days) async {
    final chosen = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(child: _EditSheet(days: days)),
    );
    if (chosen != null) await _save(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Dias de salário')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.xl),
          children: [
            Text(
              'Base do Saldo livre: ele vale até o dia anterior ao próximo '
              'salário que ainda não caiu.',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.md),
            if (_error case final error?) ...[
              FormAlert(error),
              const SizedBox(height: SpendlySpacing.md),
            ],
            if (state == null && _error == null)
              const Center(child: CircularProgressIndicator()),
            if (state == null && _error != null)
              SpendlyButton.secondary(
                label: 'Tentar de novo',
                onPressed: _load,
              ),
            if (state != null) ...[
              Wrap(
                spacing: SpendlySpacing.sm,
                children: [
                  for (final day in state.days) Chip(label: Text('Dia $day')),
                ],
              ),
              const SizedBox(height: SpendlySpacing.xs),
              Text(
                'Em meses curtos, o dia 30 vale o último dia do mês.',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: SpendlySpacing.md),
              SpendlyButton.secondary(
                label: 'Alterar dias',
                expand: true,
                onPressed: _busy ? null : () => _edit(state.days.toList()),
              ),
              if (state.suggestions.isNotEmpty) ...[
                const SizedBox(height: SpendlySpacing.xl),
                Text(
                  'Achamos nas suas receitas fixas',
                  style: textTheme.titleSmall,
                ),
                for (final suggestion in state.suggestions)
                  _SuggestionTile(
                    suggestion: suggestion,
                    enabled: !_busy && state.days.length < _maxDays,
                    onUse: () => _save([...state.days, suggestion.day]..sort()),
                  ),
                Text(
                  'Só entra como dia de salário o que você marcar.',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.enabled,
    required this.onUse,
  });

  final SalarySuggestion suggestion;
  final bool enabled;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(suggestion.description),
      subtitle: Text(
        '${formatBrl(suggestion.amountCents)} · dia ${suggestion.day}',
      ),
      trailing: suggestion.used
          ? const Text('Já usado')
          : Semantics(
              button: true,
              enabled: enabled,
              onTap: enabled ? onUse : null,
              label:
                  'Usar o dia ${suggestion.day} de ${suggestion.description}',
              excludeSemantics: true,
              child: TextButton(
                onPressed: enabled ? onUse : null,
                child: const Text('Usar também'),
              ),
            ),
    );
  }
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.days});

  final List<int> days;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final List<int> _days = [...widget.days];
  final _draft = TextEditingController();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  int? get _draftDay {
    final day = int.tryParse(_draft.text);
    return day != null && day >= 1 && day <= 31 ? day : null;
  }

  bool get _canAdd {
    final day = _draftDay;
    return day != null && !_days.contains(day) && _days.length < _maxDays;
  }

  void _add() {
    final day = _draftDay;
    if (!_canAdd || day == null) return;
    setState(() {
      _days
        ..add(day)
        ..sort();
      _draft.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        left: SpendlySpacing.lg,
        right: SpendlySpacing.lg,
        top: SpendlySpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + SpendlySpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dias de salário', style: textTheme.titleMedium),
          const SizedBox(height: SpendlySpacing.md),
          Wrap(
            spacing: SpendlySpacing.sm,
            children: [
              for (final day in _days)
                InputChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text('Dia $day'),
                  deleteButtonTooltipMessage: 'Remover o dia $day',
                  onDeleted: _days.length == 1
                      ? null
                      : () => setState(() => _days.remove(day)),
                ),
            ],
          ),
          const SizedBox(height: SpendlySpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _draft,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Adicionar dia (1 a 31)',
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: SpendlySpacing.sm),
              TextButton(
                onPressed: _canAdd ? _add : null,
                child: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            'Ao salvar, o Saldo livre é recalculado na hora. '
            'Nada do histórico muda.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: SpendlySpacing.lg),
          SpendlyButton(
            label: 'Salvar',
            expand: true,
            onPressed: () => Navigator.of(context).pop(_days),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          SpendlyButton.secondary(
            label: 'Cancelar',
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
