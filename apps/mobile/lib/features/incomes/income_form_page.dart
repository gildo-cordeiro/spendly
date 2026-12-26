import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../auth/submission_state.dart';
import '../expenses/category_picker.dart';
import '../expenses/expense_form_page.dart' show FieldLabel;
import 'income_form_cubit.dart';

class IncomeFormPage extends StatelessWidget {
  const IncomeFormPage({
    required this.initialDate,
    this.income,
    this.draft,
    super.key,
  });

  final Date initialDate;
  final Income? income;
  final PurchaseDraft? draft;

  static Future<bool?> open(
    BuildContext context, {
    required Date initialDate,
    Income? income,
    PurchaseDraft? draft,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => IncomeFormPage(
          initialDate: initialDate,
          income: income,
          draft: draft,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => IncomeFormCubit(
        context.read<ExpenseRepository>(),
        incomeId: income?.id,
      )..loadCategories(),
      child: IncomeFormView(
        initialDate: initialDate,
        income: income,
        draft: draft,
      ),
    );
  }
}

class IncomeFormView extends StatefulWidget {
  const IncomeFormView({
    required this.initialDate,
    this.income,
    this.draft,
    super.key,
  });

  final Date initialDate;
  final Income? income;
  final PurchaseDraft? draft;

  @override
  State<IncomeFormView> createState() => _IncomeFormViewState();
}

class _IncomeFormViewState extends State<IncomeFormView> {
  static const _maxDescription = 120;

  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.income?.description ?? widget.draft?.description ?? '',
  );
  late int? _amountCents =
      widget.income?.amountCents ?? widget.draft?.amountCents;
  late String? _categoryId = widget.income?.categoryId;
  late Date _date =
      widget.income?.date ?? widget.draft?.date.toDate() ?? widget.initialDate;
  late bool _recurring = widget.income?.recurring ?? false;
  late ReferenceMonth? _recurringUntil = ReferenceMonth.tryParse(
    widget.income?.recurringUntil,
  );

  ReferenceMonth? get _clampedUntil {
    final until = _recurringUntil;
    final min = ReferenceMonth.fromDate(_date.toDateTime());
    return until != null && until.compareTo(min) < 0 ? min : until;
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    IncomeRequestRecurringScopeEnum? scope;
    if (widget.income?.recurring == true && _recurring) {
      final choice = await askRecurringChoice(context, noun: 'receita');
      if (choice == null || !mounted) {
        return;
      }
      scope = choice == RecurringChoice.onlyThis
          ? IncomeRequestRecurringScopeEnum.THIS
          : IncomeRequestRecurringScopeEnum.THIS_AND_FOLLOWING;
    }
    if (!mounted) {
      return;
    }
    context.read<IncomeFormCubit>().submit(
      IncomeRequest(
        (b) => b
          ..description = _description.text.trim()
          ..amountCents = _amountCents
          ..date = _date
          ..categoryId = _categoryId
          ..recurring = _recurring
          ..recurringScope = scope
          ..recurringUntil = _recurring ? _clampedUntil?.toApi() : null,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data da receita',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  String? _validateDescription(String? text) =>
      (text?.trim() ?? '').isEmpty ? 'Informe a descrição.' : null;

  String? _validateAmount(int? cents) =>
      cents == null || cents <= 0 ? 'Informe um valor maior que zero.' : null;

  List<Category> _visibleCategories(List<Category> categories) => [
    for (final category in categories)
      if (!category.archived || category.id == widget.income?.categoryId)
        category,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IncomeFormCubit, IncomeFormState>(
      listenWhen: (previous, current) =>
          previous.submission.status != current.submission.status &&
          current.submission.status == SubmissionStatus.succeeded,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final submission = state.submission;
        final enabled = !submission.submitting;
        final fieldErrors = submission.fieldErrors;
        const gap = SizedBox(height: SpendlySpacing.lg);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.income == null ? 'Nova receita' : 'Editar receita',
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpendlySpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (submission.status == SubmissionStatus.failed &&
                        submission.message != null) ...[
                      FormAlert(submission.message!),
                      gap,
                    ],
                    SpendlyTextField(
                      label: 'Descrição',
                      hint: 'Ex.: Salário',
                      controller: _description,
                      validator: _validateDescription,
                      errorText: fieldErrors['description'],
                      enabled: enabled,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_maxDescription),
                      ],
                    ),
                    gap,
                    MoneyField(
                      label: 'Valor',
                      initialCents: _amountCents,
                      onChanged: (cents) => _amountCents = cents,
                      validator: _validateAmount,
                      errorText: fieldErrors['amountCents'],
                      enabled: enabled,
                    ),
                    gap,
                    _CategoryField(
                      state: state,
                      visibleCategories: _visibleCategories,
                      value: _categoryId,
                      errorText: fieldErrors['categoryId'],
                      enabled: enabled,
                      onChanged: (id) => setState(() => _categoryId = id),
                    ),
                    gap,
                    _DateField(
                      date: _date,
                      errorText: fieldErrors['date'],
                      onTap: enabled ? _pickDate : null,
                    ),
                    gap,
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Receita fixa'),
                      subtitle: const Text('Repete todo mês, no mesmo dia.'),
                      value: _recurring,
                      onChanged: enabled
                          ? (value) => setState(() => _recurring = value)
                          : null,
                    ),
                    if (_recurring) ...[
                      gap,
                      RecurringUntilField(
                        value: _clampedUntil,
                        min: ReferenceMonth.fromDate(_date.toDateTime()),
                        enabled: enabled,
                        onChanged: (month) =>
                            setState(() => _recurringUntil = month),
                      ),
                    ],
                    const SizedBox(height: SpendlySpacing.xl),
                    SpendlyButton(
                      label: 'Salvar receita',
                      icon: Icons.check,
                      onPressed: state.categories == null ? null : _submit,
                      loading: submission.submitting,
                      expand: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.state,
    required this.visibleCategories,
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.errorText,
  });

  final IncomeFormState state;
  final List<Category> Function(List<Category>) visibleCategories;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final categories = state.categories;
    final error = state.categoriesError;
    if (categories == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Categoria'),
          const SizedBox(height: SpendlySpacing.sm),
          if (error == null)
            const LinearProgressIndicator(
              semanticsLabel: 'Carregando categorias',
            )
          else ...[
            Text(error),
            TextButton(
              onPressed: context.read<IncomeFormCubit>().loadCategories,
              child: const Text('Tentar de novo'),
            ),
          ],
        ],
      );
    }
    return CategoryPickerField(
      categories: visibleCategories(categories),
      value: value,
      errorText: errorText,
      enabled: enabled,
      groupByBudget: false,
      flatGroupLabel: 'Receitas',
      onChanged: onChanged,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap, this.errorText});

  final Date date;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final formatted = formatDate(date);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Data da receita, $formatted',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Data da receita',
            errorText: errorText,
            enabled: onTap != null,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(formatted),
        ),
      ),
    );
  }
}
