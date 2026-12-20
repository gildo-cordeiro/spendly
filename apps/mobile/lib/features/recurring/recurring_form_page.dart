import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';

class RecurringFormPage extends StatefulWidget {
  const RecurringFormPage({this.item, super.key});

  final RecurringExpense? item;

  /// Devolve a mensagem de sucesso, ou nulo se o usuário cancelou.
  static Future<String?> open(BuildContext context, {RecurringExpense? item}) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => RecurringFormPage(item: item)),
    );
  }

  @override
  State<RecurringFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.item?.description ?? '',
  );
  late final _day = TextEditingController(
    text: widget.item == null ? '' : '${widget.item!.dayOfMonth}',
  );
  late int? _cents = widget.item?.amountCents;
  late String? _categoryId = widget.item?.category.id;
  List<Category> _categories = const [];
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _description.dispose();
    _day.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await context
          .read<ExpenseRepository>()
          .listCategories();
      if (mounted) setState(() => _categories = categories);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    }
  }

  Future<void> _save() async {
    final cents = _cents;
    final categoryId = _categoryId;
    if (!_formKey.currentState!.validate() ||
        cents == null ||
        categoryId == null) {
      return;
    }
    final repository = context.read<ExpenseRepository>();
    final item = widget.item;
    final request = RecurringExpenseRequest(
      (b) => b
        ..description = _description.text.trim()
        ..amountCents = cents
        ..categoryId = categoryId
        ..dayOfMonth = int.parse(_day.text.trim()),
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (item == null) {
        await repository.createRecurringExpense(request);
      } else {
        await repository.updateRecurringExpense(item.id, request);
      }
      if (mounted) {
        Navigator.of(context)
            .pop(item == null ? 'Despesa fixa criada.' : 'Despesa fixa salva.');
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
    final options = [
      for (final category in _categories)
        if (!category.archived || category.id == _categoryId) category,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'Nova despesa fixa' : 'Editar despesa fixa',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.lg),
          children: [
            if (_error != null) ...[
              FormAlert(_error!),
              const SizedBox(height: SpendlySpacing.md),
            ],
            SpendlyTextField(
              label: 'Descrição',
              controller: _description,
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? 'Informe a descrição.' : null,
            ),
            const SizedBox(height: SpendlySpacing.md),
            MoneyField(
              label: 'Valor mensal',
              initialCents: _cents,
              onChanged: (cents) => _cents = cents,
              validator: (cents) => cents == null || cents <= 0
                  ? 'Informe um valor maior que zero.'
                  : null,
            ),
            const SizedBox(height: SpendlySpacing.md),
            DropdownButtonFormField<String>(
              initialValue: options.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                for (final category in options)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
              validator: (value) =>
                  value == null ? 'Escolha a categoria.' : null,
            ),
            const SizedBox(height: SpendlySpacing.md),
            SpendlyTextField(
              label: 'Dia do vencimento (1 a 31)',
              controller: _day,
              keyboardType: TextInputType.number,
              validator: (text) {
                final day = int.tryParse((text ?? '').trim());
                return day == null || day < 1 || day > 31
                    ? 'Informe um dia entre 1 e 31.'
                    : null;
              },
            ),
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Salvar despesa fixa',
              loading: _saving,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
