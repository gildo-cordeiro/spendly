import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import 'settlement_cubit.dart';

class SettlementSettingsPage extends StatefulWidget {
  const SettlementSettingsPage({required this.settlement, super.key});

  final Settlement settlement;

  static Future<void> open(
    BuildContext context, {
    required SettlementCubit cubit,
  }) {
    final settlement = cubit.state.settlement;
    if (settlement == null) return Future.value();
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: SettlementSettingsPage(settlement: settlement),
        ),
      ),
    );
  }

  @override
  State<SettlementSettingsPage> createState() => _SettlementSettingsPageState();
}

class _SettlementSettingsPageState extends State<SettlementSettingsPage> {
  late bool _enabled = widget.settlement.enabled;
  late SettlementRuleModeEnum _mode = widget.settlement.rule.mode;
  late final TextEditingController _first;
  late ReferenceMonth _effectiveFrom = _thisMonth.next;

  ReferenceMonth get _thisMonth => ReferenceMonth.fromDate(DateTime.now());

  SettlementPerson get _firstPerson => widget.settlement.people.first;

  SettlementPerson get _secondPerson => widget.settlement.people[1];

  int get _initialFirstPercent {
    final rule = widget.settlement.rule;
    final points = rule.customBasisPoints;
    if (rule.mode != SettlementRuleModeEnum.CUSTOM || points == null) return 50;
    final first = rule.customUserId == _firstPerson.id
        ? points
        : 10000 - points;
    return (first / 100).round();
  }

  @override
  void initState() {
    super.initState();
    _first = TextEditingController(text: '$_initialFirstPercent');
  }

  @override
  void dispose() {
    _first.dispose();
    super.dispose();
  }

  int? get _firstPercent => int.tryParse(_first.text);

  bool get _splitChanged {
    final rule = widget.settlement.rule;
    if (_mode != rule.mode) return true;
    if (_mode != SettlementRuleModeEnum.CUSTOM) return false;
    return rule.customUserId != _firstPerson.id ||
        (_firstPercent ?? -1) * 100 != rule.customBasisPoints;
  }

  List<ReferenceMonth> get _monthOptions {
    var month = _thisMonth;
    for (var i = 0; i < 3; i++) {
      month = month.previous;
    }
    return [for (var i = 0; i < 5; i++) _advance(month, i)];
  }

  ReferenceMonth _advance(ReferenceMonth month, int steps) {
    var result = month;
    for (var i = 0; i < steps; i++) {
      result = result.next;
    }
    return result;
  }

  String _monthLabel(ReferenceMonth month) {
    final suffix = month == _thisMonth.next
        ? ' (próximo mês)'
        : month == _thisMonth
        ? ' (mês atual)'
        : '';
    return '${month.label}$suffix';
  }

  Future<void> _save() async {
    final cubit = context.read<SettlementCubit>();
    SettlementSplitRequest? split;
    if (_enabled && _splitChanged) {
      final percent = _firstPercent;
      final custom = _mode == SettlementRuleModeEnum.CUSTOM;
      if (custom && (percent == null || percent < 1 || percent > 99)) {
        setState(() {});
        return;
      }
      split = SettlementSplitRequest(
        (b) => b
          ..mode = SettlementSplitRequestModeEnum.valueOf(_mode.name)
          ..effectiveFrom = _effectiveFrom.toApi()
          ..customUserId = custom ? _firstPerson.id : null
          ..customBasisPoints = custom ? percent! * 100 : null,
      );
    }
    final saved = await cubit.updateSettings(
      SettlementSettingsRequest(
        (b) => b
          ..enabled = _enabled
          ..split = split?.toBuilder(),
      ),
    );
    if (saved && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettlementCubit>().state;
    final theme = Theme.of(context).textTheme;
    final percent = _firstPercent;
    final percentError =
        _mode == SettlementRuleModeEnum.CUSTOM &&
            (percent == null || percent < 1 || percent > 99)
        ? 'Use uma porcentagem de 1 a 99.'
        : null;
    final people = widget.settlement.people;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar acerto')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.lg),
          children: [
            if (state.message != null) ...[
              FormAlert(state.message!),
              const SizedBox(height: SpendlySpacing.md),
            ],
            SpendlyCard(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Usar acerto de contas'),
                subtitle: const Text(
                  'Desligado, some do Casal e dos avisos. Nada é apagado e, '
                  'ao religar, tudo volta.',
                ),
                value: _enabled,
                onChanged: state.busy
                    ? null
                    : (value) => setState(() => _enabled = value),
              ),
            ),
            if (_enabled && people.length == 2) ...[
              const SizedBox(height: SpendlySpacing.lg),
              Text('Como dividir', style: theme.titleSmall),
              RadioGroup<SettlementRuleModeEnum>(
                groupValue: _mode,
                onChanged: (value) {
                  if (value != null) setState(() => _mode = value);
                },
                child: const Column(
                  children: [
                    RadioListTile<SettlementRuleModeEnum>(
                      value: SettlementRuleModeEnum.EQUAL,
                      title: Text('Meio a meio (50/50)'),
                      subtitle: Text('Cada um arca com metade do total.'),
                    ),
                    RadioListTile<SettlementRuleModeEnum>(
                      value: SettlementRuleModeEnum.INCOME,
                      title: Text('Proporcional à renda do mês'),
                      subtitle: Text(
                        'Quem ganha mais paga uma parte maior, conforme as '
                        'receitas do Casal no mês. Sem receita, meio a meio.',
                      ),
                    ),
                    RadioListTile<SettlementRuleModeEnum>(
                      value: SettlementRuleModeEnum.CUSTOM,
                      title: Text('Personalizado'),
                      subtitle: Text('Você define a porcentagem de cada um.'),
                    ),
                  ],
                ),
              ),
              if (_mode == SettlementRuleModeEnum.CUSTOM) ...[
                const SizedBox(height: SpendlySpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SpendlyTextField(
                        label: '${_firstPerson.name.split(' ').first} (%)',
                        controller: _first,
                        keyboardType: TextInputType.number,
                        errorText: percentError,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: SpendlySpacing.md),
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText:
                              '${_secondPerson.name.split(' ').first} (%)',
                        ),
                        child: Text(percent == null ? '' : '${100 - percent}'),
                      ),
                    ),
                  ],
                ),
              ],
              if (_splitChanged) ...[
                const SizedBox(height: SpendlySpacing.lg),
                SpendlySelectField<ReferenceMonth>(
                  label: 'Vale a partir de',
                  options: [
                    for (final month in _monthOptions)
                      SelectOption(value: month, label: _monthLabel(month)),
                  ],
                  value: _effectiveFrom,
                  helperText: 'Meses anteriores mantêm a regra que tinham.',
                  onChanged: (month) => setState(() => _effectiveFrom = month),
                ),
                if (_effectiveFrom.compareTo(_thisMonth) < 0)
                  Padding(
                    padding: const EdgeInsets.only(top: SpendlySpacing.sm),
                    child: Text(
                      'Escolher um mês passado recalcula o saldo daquele mês '
                      'e dos seguintes que usam esta regra.',
                      style: theme.bodySmall?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                  ),
              ],
            ],
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: 'Salvar',
              expand: true,
              loading: state.busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
