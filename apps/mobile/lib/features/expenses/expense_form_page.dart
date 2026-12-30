import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../../core/notification_import/repeated_fixed_expense.dart';
import '../auth/submission_state.dart';
import '../cards/card_labels.dart';
import '../cards/cards_page.dart';
import 'category_picker.dart';
import 'expense_form_cubit.dart';
import 'expense_labels.dart';
import 'repeated_fixed_alert.dart';

class ExpenseFormPage extends StatelessWidget {
  const ExpenseFormPage({
    required this.initialDate,
    this.expense,
    this.draft,
    this.repeated,
    super.key,
  });

  final Date initialDate;
  final Expense? expense;
  final PurchaseDraft? draft;
  final RepeatedFixedExpense? repeated;

  static Future<bool?> open(
    BuildContext context, {
    required Date initialDate,
    Expense? expense,
    PurchaseDraft? draft,
    RepeatedFixedExpense? repeated,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ExpenseFormPage(
          initialDate: initialDate,
          expense: expense,
          draft: draft,
          repeated: repeated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExpenseFormCubit(
        context.read<ExpenseRepository>(),
        expenseId: expense?.id,
      )..loadCategories(),
      child: ExpenseFormView(
        initialDate: initialDate,
        expense: expense,
        draft: draft,
        repeated: repeated,
      ),
    );
  }
}

class ExpenseFormView extends StatefulWidget {
  const ExpenseFormView({
    required this.initialDate,
    this.expense,
    this.draft,
    this.repeated,
    super.key,
  });

  final Date initialDate;
  final Expense? expense;
  final PurchaseDraft? draft;
  final RepeatedFixedExpense? repeated;

  @override
  State<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends State<ExpenseFormView> {
  static const _maxDescription = 120;
  static const _maxNote = 500;
  static const _maxInstallments = 60;

  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.expense?.description ?? widget.draft?.description ?? '',
  );
  late final _note = TextEditingController(text: widget.expense?.note ?? '');
  late int? _amountCents =
      widget.expense?.amountCents ?? widget.draft?.amountCents;
  late String? _categoryId = widget.expense?.category.id;
  late String? _paymentMethod =
      widget.expense?.paymentMethod.name ?? widget.draft?.paymentMethod;
  late Date _date =
      widget.expense?.date ?? widget.draft?.date.toDate() ?? widget.initialDate;
  late int _installmentCount = widget.expense?.installmentCount ?? 1;
  late int _firstInstallmentNumber =
      widget.expense?.firstInstallmentNumber ?? 1;
  bool _amountIsInstallment = false;
  late bool _recurring = widget.expense?.recurring ?? false;
  late ReferenceMonth? _recurringUntil = ReferenceMonth.tryParse(
    widget.expense?.recurringUntil,
  );
  late String? _cardId = widget.expense?.card?.id;
  late String? _paidBy = widget.expense?.paidBy.id;
  bool? _paidChoice;
  bool _repeatedDismissed = false;

  bool get _isInstallmentPurchase => _installmentCount > 1 && !_recurring;

  bool get _inProgress => _isInstallmentPurchase && _firstInstallmentNumber > 1;

  bool get _usesCard => _paymentMethod == 'CREDIT';

  bool get _showsPaid =>
      widget.expense == null && _paymentMethod != null && !_usesCard;

  bool get _paidByDefault =>
      !_recurring &&
      _installmentCount == 1 &&
      !_date.toDateTime().isAfter(DateTime.now());

  bool get _paid => _paidChoice ?? _paidByDefault;

  List<SelectOption<String>>? get _payerOptions {
    final repository = context.read<ExpenseRepository>();
    if (repository.profile != 'COUPLE' ||
        repository.coupleMembers.length != 2) {
      return null;
    }
    return [
      for (final member in repository.coupleMembers)
        SelectOption(value: member.id, label: member.name),
    ];
  }

  bool get _hasPaidInstallments =>
      widget.expense?.installments.any((installment) => installment.paid) ??
      false;

  ReferenceMonth? get _clampedUntil {
    final until = _recurringUntil;
    final min = ReferenceMonth.fromDate(_date.toDateTime());
    return until != null && until.compareTo(min) < 0 ? min : until;
  }

  @override
  void dispose() {
    _description.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _categoryId == null ||
        _paymentMethod == null) {
      return;
    }
    ExpenseRequestRecurringScopeEnum? scope;
    if (widget.expense?.recurring == true && _recurring) {
      final choice = await askRecurringChoice(context, noun: 'despesa');
      if (choice == null || !mounted) {
        return;
      }
      scope = choice == RecurringChoice.onlyThis
          ? ExpenseRequestRecurringScopeEnum.THIS
          : ExpenseRequestRecurringScopeEnum.THIS_AND_FOLLOWING;
    }
    if (!mounted) {
      return;
    }
    context.read<ExpenseFormCubit>().submit(
      ExpenseRequest(
        (b) => b
          ..description = _description.text.trim()
          ..note = _note.text.trim()
          ..amountCents = _amountCents
          ..categoryId = _categoryId
          ..paymentMethod = ExpenseRequestPaymentMethodEnum.valueOf(
            _paymentMethod!,
          )
          ..date = _date
          ..installmentCount = _installmentCount
          ..firstInstallmentNumber = _isInstallmentPurchase
              ? _firstInstallmentNumber
              : null
          ..amountType = _isInstallmentPurchase
              ? (_amountIsInstallment
                    ? ExpenseRequestAmountTypeEnum.INSTALLMENT
                    : ExpenseRequestAmountTypeEnum.TOTAL)
              : null
          ..recurring = _recurring
          ..recurringScope = scope
          ..recurringUntil = _recurring ? _clampedUntil?.toApi() : null
          ..cardId = _usesCard
              ? _cardId ??
                    _cardFromDraft(context.read<ExpenseFormCubit>().state.cards)
              : null
          ..paidBy = _payerOptions == null ? null : _paidBy
          ..paid = _showsPaid ? _paidChoice : null,
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data da compra',
    );
    if (picked != null && mounted) {
      setState(() => _date = picked.toDate());
    }
  }

  String? _validateDescription(String? text) {
    final description = text?.trim() ?? '';
    if (description.isEmpty) {
      return 'Informe a descrição.';
    }
    return null;
  }

  String? _validateAmount(int? cents) {
    if (cents == null || cents <= 0) {
      return 'Informe um valor maior que zero.';
    }
    return null;
  }

  String? _cardFromDraft(List<Card>? cards) {
    final digits = widget.draft?.cardLastDigits;
    if (digits == null) {
      return null;
    }
    for (final card in cards ?? const <Card>[]) {
      if (card.lastDigits == digits) {
        return card.id;
      }
    }
    return null;
  }

  List<Card> _cardsFor(List<Card>? cards) {
    final current = widget.expense?.card;
    final loaded = cards ?? const <Card>[];
    return [
      ...loaded,
      if (current != null && !loaded.any((card) => card.id == current.id))
        current,
    ];
  }

  List<Category> _visibleCategories(List<Category> categories) {
    final current = widget.expense?.category;
    final visible = [
      for (final category in categories)
        if (!category.archived || category.id == current?.id) category,
    ];
    if (current != null && !visible.any((c) => c.id == current.id)) {
      visible.add(current);
    }
    return visible;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExpenseFormCubit, ExpenseFormState>(
      listenWhen: (previous, current) =>
          previous.submission.status != current.submission.status &&
          current.submission.status == SubmissionStatus.succeeded,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final submission = state.submission;
        final enabled = !submission.submitting;
        final locked = _hasPaidInstallments;
        final fieldErrors = submission.fieldErrors;
        const gap = SizedBox(height: SpendlySpacing.lg);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.expense == null ? 'Nova despesa' : 'Editar despesa',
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
                    if (widget.repeated case final fixed?
                        when !_repeatedDismissed) ...[
                      RepeatedFixedAlert(
                        fixed: fixed,
                        onAlreadyRegistered: () =>
                            Navigator.of(context).pop(true),
                        onRegisterAnyway: () =>
                            setState(() => _repeatedDismissed = true),
                      ),
                      gap,
                    ],
                    if (submission.status == SubmissionStatus.failed &&
                        submission.message != null) ...[
                      FormAlert(submission.message!),
                      gap,
                    ],
                    if (context.read<ExpenseRepository>().coupleAvailable) ...[
                      _ProfileNotice(
                        profile: context.read<ExpenseRepository>().profile,
                        editing: widget.expense != null,
                      ),
                      gap,
                    ],
                    if (_payerOptions case final payers?) ...[
                      SpendlySelectField<String>(
                        label: 'Quem pagou',
                        options: payers,
                        value: _paidBy,
                        helperText: 'Usado no acerto de contas do casal.',
                        enabled: enabled,
                        onChanged: (id) => setState(() => _paidBy = id),
                      ),
                      gap,
                    ],
                    if (locked) ...[
                      Text(
                        'Esta despesa tem parcelas pagas: valor, data e número '
                        'de parcelas não podem mudar.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.palette.textSecondary),
                      ),
                      gap,
                    ],
                    SpendlyTextField(
                      label: 'Descrição',
                      hint: 'Ex.: Mercado',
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
                      label: _isInstallmentPurchase && _amountIsInstallment
                          ? 'Valor da parcela'
                          : 'Valor total',
                      initialCents: _amountCents,
                      onChanged: (cents) => _amountCents = cents,
                      validator: _validateAmount,
                      errorText: fieldErrors['amountCents'],
                      enabled: enabled && !locked,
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
                    ChoiceField(
                      label: 'Forma de pagamento',
                      hideLabel: true,
                      options: [
                        for (final MapEntry(:key, :value)
                            in paymentMethodLabels.entries)
                          ChoiceOption(value: key, label: value),
                      ],
                      value: _paymentMethod,
                      requiredMessage: 'Escolha a forma de pagamento.',
                      errorText: fieldErrors['paymentMethod'],
                      enabled: enabled,
                      onChanged: (method) =>
                          setState(() => _paymentMethod = method),
                    ),
                    gap,
                    if (_usesCard && _cardsFor(state.cards).isEmpty) ...[
                      _NoCardNotice(
                        loading: state.cards == null && !state.cardsFailed,
                        failed: state.cardsFailed,
                      ),
                      gap,
                    ],
                    _FieldPair(
                      first: _usesCard && _cardsFor(state.cards).isNotEmpty
                          ? SpendlySelectField<String?>(
                              label: 'Cartão',
                              value: _cardId ?? _cardFromDraft(state.cards),
                              errorText: fieldErrors['cardId'],
                              options: [
                                const SelectOption<String?>(
                                  value: null,
                                  label: 'Sem cartão',
                                ),
                                for (final card in _cardsFor(state.cards))
                                  SelectOption<String?>(
                                    value: card.id,
                                    label: cardLabel(card),
                                  ),
                              ],
                              onChanged: enabled
                                  ? (id) => setState(() => _cardId = id)
                                  : null,
                            )
                          : null,
                      second: _DateField(
                        date: _date,
                        label: _inProgress
                            ? 'Data da parcela atual'
                            : 'Data da compra',
                        errorText: fieldErrors['date'],
                        onTap: enabled && !locked ? _pickDate : null,
                      ),
                    ),
                    gap,
                    _FieldPair(
                      first: SpendlySelectField<int>(
                        label: 'Parcelas',
                        value: _installmentCount,
                        errorText: fieldErrors['installmentCount'],
                        options: [
                          for (
                            var count = 1;
                            count <= _maxInstallments;
                            count++
                          )
                            SelectOption(
                              value: count,
                              label: count == 1 ? 'À vista' : '${count}x',
                            ),
                        ],
                        onChanged: enabled && !locked && !_recurring
                            ? (count) => setState(() {
                                _installmentCount = count;
                                if (_firstInstallmentNumber >
                                    _installmentCount) {
                                  _firstInstallmentNumber = 1;
                                }
                              })
                            : null,
                      ),
                      second: _isInstallmentPurchase
                          ? SpendlySelectField<int>(
                              label: 'Parcela atual',
                              value: _firstInstallmentNumber,
                              errorText: fieldErrors['firstInstallmentNumber'],
                              options: [
                                for (var n = 1; n <= _installmentCount; n++)
                                  SelectOption(value: n, label: '$n'),
                              ],
                              onChanged: enabled && !locked
                                  ? (value) => setState(
                                      () => _firstInstallmentNumber = value,
                                    )
                                  : null,
                            )
                          : null,
                    ),
                    gap,
                    if (_isInstallmentPurchase) ...[
                      ChoiceField(
                        label: 'O valor informado é',
                        hideLabel: true,
                        options: const [
                          ChoiceOption(
                            value: 'total',
                            label: 'Total da compra',
                          ),
                          ChoiceOption(
                            value: 'installment',
                            label: 'Valor da parcela',
                          ),
                        ],
                        value: _amountIsInstallment ? 'installment' : 'total',
                        enabled: enabled && !locked,
                        onChanged: (value) => setState(
                          () => _amountIsInstallment = value == 'installment',
                        ),
                      ),
                      gap,
                    ],
                    SpendlyTextField(
                      label: 'Observação (opcional)',
                      hint: 'Ex.: Plano anual do Thor, renovar em dezembro',
                      controller: _note,
                      errorText: fieldErrors['note'],
                      enabled: enabled,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: _maxNote,
                    ),
                    gap,
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Despesa fixa'),
                      subtitle: const Text(
                        'Repete todo mês, no mesmo dia. Só à vista.',
                      ),
                      value: _recurring,
                      onChanged: enabled
                          ? (value) => setState(() {
                              _recurring = value;
                              if (value) _installmentCount = 1;
                            })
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
                    if (_showsPaid)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Já paguei'),
                        subtitle: Text(
                          _paid ? 'Desconta do Saldo livre agora.' : 'Fica como a pagar até você marcar o pagamento.',
                        ),
                        value: _paid,
                        onChanged: enabled
                            ? (value) => setState(() => _paidChoice = value)
                            : null,
                      ),
                    const SizedBox(height: SpendlySpacing.xl),
                    SpendlyButton(
                      label: 'Salvar despesa',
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

class _ProfileNotice extends StatelessWidget {
  const _ProfileNotice({required this.profile, required this.editing});

  final String profile;
  final bool editing;

  @override
  Widget build(BuildContext context) {
    final label = profileLabel(profile);
    return Semantics(
      container: true,
      label: editing ? 'Perfil da despesa: $label' : 'Será salva em: $label',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(
            profile == 'COUPLE' ? Icons.favorite_border : Icons.person_outline,
            size: 18,
            color: context.palette.primary,
          ),
          const SizedBox(width: SpendlySpacing.sm),
          Expanded(
            child: Text(
              editing ? 'Perfil: $label' : 'Será salva no perfil $label',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoCardNotice extends StatelessWidget {
  const _NoCardNotice({required this.loading, required this.failed});

  final bool loading;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.palette.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Cartão'),
        const SizedBox(height: SpendlySpacing.xs),
        if (loading)
          const LinearProgressIndicator(semanticsLabel: 'Carregando cartões')
        else if (failed) ...[
          Text('Não foi possível carregar seus cartões.', style: secondary),
          TextButton(
            onPressed: context.read<ExpenseFormCubit>().loadCards,
            child: const Text('Tentar de novo'),
          ),
        ] else ...[
          Text('Você ainda não tem cartão cadastrado.', style: secondary),
          TextButton(
            onPressed: () async {
              final cubit = context.read<ExpenseFormCubit>();
              await CardsPage.open(context);
              await cubit.loadCards();
            },
            child: const Text('Cadastrar cartão'),
          ),
        ],
      ],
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

  final ExpenseFormState state;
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
              onPressed: context.read<ExpenseFormCubit>().loadCategories,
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
      onChanged: onChanged,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.label,
    required this.onTap,
    this.errorText,
  });

  final Date date;
  final String label;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final formatted = formatDate(date);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$label, $formatted',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            enabled: onTap != null,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(formatted, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

class _FieldPair extends StatelessWidget {
  static const _minPairWidth = 300.0;
  static const _maxPairTextScale = 1.15;

  const _FieldPair({this.first, this.second});

  final Widget? first;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    final fields = [?first, ?second];
    if (fields.length == 1) {
      return fields.single;
    }
    final fitsSideBySide =
        MediaQuery.textScalerOf(context).scale(1) <= _maxPairTextScale;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!fitsSideBySide || constraints.maxWidth < _minPairWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              fields.first,
              const SizedBox(height: SpendlySpacing.lg),
              fields.last,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields.first),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(child: fields.last),
          ],
        );
      },
    );
  }
}

class ChoiceOption {
  const ChoiceOption({required this.value, required this.label, this.icon});

  final String value;
  final String label;
  final IconData? icon;
}

class ChoiceField extends StatelessWidget {
  static const _maxSideBySide = 2;

  const ChoiceField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.requiredMessage,
    this.errorText,
    this.enabled = true,
    this.hideLabel = false,
    super.key,
  });

  final String label;
  final bool hideLabel;
  final List<ChoiceOption> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final String? requiredMessage;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => value == null ? requiredMessage : null,
      builder: (field) {
        final error = field.errorText ?? errorText;
        Widget pill(ChoiceOption option, {bool expand = false}) => ChoicePill(
          label: option.label,
          icon: option.icon,
          expand: expand,
          selected: option.value == value,
          onSelected: enabled
              ? () {
                  onChanged(option.value);
                  field.didChange(option.value);
                }
              : null,
        );
        return Semantics(
          label: label,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!hideLabel) ...[
                FieldLabel(label),
                const SizedBox(height: SpendlySpacing.sm),
              ],
              if (options.length <= _maxSideBySide)
                Row(
                  children: [
                    for (final (index, option) in options.indexed) ...[
                      if (index > 0) const SizedBox(width: SpendlySpacing.sm),
                      Expanded(child: pill(option, expand: true)),
                    ],
                  ],
                )
              else
                Wrap(
                  spacing: SpendlySpacing.sm,
                  runSpacing: SpendlySpacing.sm,
                  children: [for (final option in options) pill(option)],
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(
                    top: SpendlySpacing.xs,
                    left: SpendlySpacing.lg,
                  ),
                  child: Text(
                    error,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.palette.danger),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.palette.textSecondary),
      ),
    );
  }
}
