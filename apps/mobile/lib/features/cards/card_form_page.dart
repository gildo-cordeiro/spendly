import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/submission_state.dart';
import '../categories/category_form_page.dart' show ColorField;
import '../expenses/expense_form_page.dart';
import 'card_form_cubit.dart';
import '../expenses/expense_labels.dart';
import 'card_labels.dart';

class CardFormPage extends StatelessWidget {
  const CardFormPage({this.card, super.key});

  final Card? card;

  static Future<String?> open(BuildContext context, {Card? card}) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CardFormPage(card: card),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CardFormCubit(context.read<ExpenseRepository>(), cardId: card?.id),
      child: CardFormView(card: card),
    );
  }
}

class CardFormView extends StatefulWidget {
  const CardFormView({this.card, super.key});

  final Card? card;

  @override
  State<CardFormView> createState() => _CardFormViewState();
}

class _CardFormViewState extends State<CardFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.card?.name ?? '');
  late final _lastDigits = TextEditingController(
    text: widget.card?.lastDigits ?? '',
  );
  late String? _brand = widget.card?.brand.name;
  late int? _closingDay = widget.card?.closingDay;
  late int? _dueDay = widget.card?.dueDay;
  late String _color = widget.card?.color ?? categoryColorOptions.keys.first;

  @override
  void dispose() {
    _name.dispose();
    _lastDigits.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate() ||
        _brand == null ||
        _closingDay == null ||
        _dueDay == null) {
      return;
    }
    final digits = _lastDigits.text.trim();
    context.read<CardFormCubit>().save(
      CardRequest(
        (b) => b
          ..name = _name.text.trim()
          ..brand = CardRequestBrandEnum.valueOf(_brand!)
          ..lastDigits = digits.isEmpty ? null : digits
          ..color = _color
          ..closingDay = _closingDay
          ..dueDay = _dueDay,
      ),
    );
  }

  String? _validateName(String? text) =>
      (text?.trim() ?? '').isEmpty ? 'Informe o apelido.' : null;

  String? _validateDigits(String? text) {
    final digits = text?.trim() ?? '';
    return digits.isEmpty || RegExp(r'^\d{4}$').hasMatch(digits)
        ? null
        : 'Use os 4 últimos dígitos.';
  }

  Widget _dayField({
    required String label,
    required int? value,
    required String? errorText,
    required bool enabled,
    required ValueChanged<int?> onChanged,
    String? helper,
  }) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        errorText: errorText,
      ),
      validator: (day) => day == null ? 'Escolha o dia.' : null,
      items: [
        for (var day = 1; day <= 31; day++)
          DropdownMenuItem(value: day, child: Text('Dia $day')),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CardFormCubit, SubmissionState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == SubmissionStatus.succeeded,
      listener: (context, state) => Navigator.of(context).pop(state.message),
      builder: (context, submission) {
        final enabled = !submission.submitting;
        final errors = submission.fieldErrors;
        const gap = SizedBox(height: SpendlySpacing.lg);
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.card == null ? 'Novo cartão' : 'Editar cartão'),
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
                    if (widget.card != null) ...[
                      Text(
                        'Mudar fechamento ou vencimento vale para as próximas '
                        'compras; as parcelas já geradas não mudam.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.palette.textSecondary),
                      ),
                      gap,
                    ],
                    SpendlyTextField(
                      label: 'Apelido',
                      hint: 'Ex.: Nubank',
                      controller: _name,
                      validator: _validateName,
                      errorText: errors['name'],
                      enabled: enabled,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(50)],
                    ),
                    gap,
                    ChoiceField(
                      label: 'Bandeira',
                      options: [
                        for (final MapEntry(:key, :value)
                            in cardBrandLabels.entries)
                          ChoiceOption(value: key, label: value),
                      ],
                      value: _brand,
                      requiredMessage: 'Escolha a bandeira.',
                      errorText: errors['brand'],
                      enabled: enabled,
                      onChanged: (brand) => setState(() => _brand = brand),
                    ),
                    gap,
                    SpendlyTextField(
                      label: 'Final do cartão (opcional)',
                      hint: '1234',
                      controller: _lastDigits,
                      validator: _validateDigits,
                      errorText: errors['lastDigits'],
                      enabled: enabled,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                    ),
                    gap,
                    ColorField(
                      value: _color,
                      errorText: errors['color'],
                      onChanged: enabled
                          ? (color) => setState(() => _color = color)
                          : null,
                    ),
                    gap,
                    _dayField(
                      label: 'Dia de fechamento',
                      helper:
                          'Compras a partir desse dia entram na fatura '
                          'seguinte.',
                      value: _closingDay,
                      errorText: errors['closingDay'],
                      enabled: enabled,
                      onChanged: (day) => setState(() => _closingDay = day),
                    ),
                    gap,
                    _dayField(
                      label: 'Dia de vencimento',
                      value: _dueDay,
                      errorText: errors['dueDay'],
                      enabled: enabled,
                      onChanged: (day) => setState(() => _dueDay = day),
                    ),
                    const SizedBox(height: SpendlySpacing.xl),
                    SpendlyButton(
                      label: 'Salvar cartão',
                      icon: Icons.check,
                      onPressed: _submit,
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
