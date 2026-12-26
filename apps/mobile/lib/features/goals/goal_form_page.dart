import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';

class GoalFormPage extends StatefulWidget {
  const GoalFormPage({this.goal, super.key});

  final Goal? goal;

  /// Devolve a mensagem de sucesso, ou nulo se o usuário cancelou.
  static Future<String?> open(BuildContext context, {Goal? goal}) {
    return Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => GoalFormPage(goal: goal)));
  }

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.goal?.name ?? '');
  late int? _cents = widget.goal?.targetCents;
  late Date? _deadline = widget.goal?.deadline;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline?.toDateTime() ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Prazo da meta',
    );
    if (picked != null && mounted) {
      setState(() => _deadline = picked.toDate());
    }
  }

  Future<void> _save() async {
    final cents = _cents;
    if (!_formKey.currentState!.validate() || cents == null) return;
    final repository = context.read<ExpenseRepository>();
    final goal = widget.goal;
    final request = GoalRequest(
      (b) => b
        ..name = _name.text.trim()
        ..targetCents = cents
        ..deadline = _deadline,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (goal == null) {
        await repository.createGoal(request);
      } else {
        await repository.updateGoal(goal.id, request);
      }
      if (mounted) {
        Navigator.of(context)
            .pop(goal == null ? 'Meta criada.' : 'Meta salva.');
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = failure.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline = _deadline;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goal == null ? 'Nova meta' : 'Editar meta'),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(SpendlySpacing.lg),
            children: [
              if (_error != null) ...[
                FormAlert(_error!),
                const SizedBox(height: SpendlySpacing.md),
              ],
              SpendlyTextField(
                label: 'Nome da meta',
                controller: _name,
                validator: (text) => (text ?? '').trim().isEmpty
                    ? 'Informe o nome da meta.'
                    : null,
              ),
              const SizedBox(height: SpendlySpacing.md),
              MoneyField(
                label: 'Valor da meta',
                initialCents: _cents,
                onChanged: (cents) => _cents = cents,
                validator: (cents) => cents == null || cents <= 0
                    ? 'Informe um valor maior que zero.'
                    : null,
              ),
              const SizedBox(height: SpendlySpacing.md),
              OutlinedButton.icon(
                onPressed: _pickDeadline,
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  deadline == null
                      ? 'Definir prazo (opcional)'
                      : 'Prazo: ${formatDate(deadline)}',
                ),
              ),
              if (deadline != null)
                TextButton(
                  onPressed: () => setState(() => _deadline = null),
                  child: const Text('Remover prazo'),
                ),
              const SizedBox(height: SpendlySpacing.xl),
              SpendlyButton(
                label: 'Salvar meta',
                loading: _saving,
                expand: true,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
