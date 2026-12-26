import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/shared_account/shared_account_repository.dart';
import 'settlement_cubit.dart';
import 'settlement_payment_sheet.dart';
import 'settlement_settings_page.dart';

class SettlementPage extends StatelessWidget {
  const SettlementPage({required this.month, super.key});

  final ReferenceMonth month;

  static Future<void> open(
    BuildContext context, {
    required ReferenceMonth month,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => SettlementPage(month: month)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SettlementCubit(context.read<SharedAccountRepository>(), month)
            ..load(),
      child: const SettlementView(),
    );
  }
}

class SettlementView extends StatefulWidget {
  const SettlementView({super.key});

  @override
  State<SettlementView> createState() => _SettlementViewState();
}

class _SettlementViewState extends State<SettlementView> {
  static const _visibleExpenses = 5;
  var _showAllExpenses = false;

  Color _colorOf(Settlement settlement, SettlementPerson person) =>
      person.id == settlement.people.firstOrNull?.id
      ? SpendlyMascotColors.blue
      : SpendlyMascotColors.coral;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettlementCubit>();
    final state = context.watch<SettlementCubit>().state;
    final settlement = state.settlement;
    final ready =
        settlement != null &&
        settlement.enabled &&
        settlement.members.length == 2;
    return BlocListener<SettlementCubit, SettlementState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.notice!))),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Acerto de contas'),
          actions: [
            IconButton(
              tooltip: 'Configurar acerto',
              icon: const Icon(Icons.tune),
              onPressed: settlement == null
                  ? null
                  : () => SettlementSettingsPage.open(context, cubit: cubit),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.all(SpendlySpacing.lg),
              children: [
                MonthPicker(
                  value: state.month,
                  expand: true,
                  onChanged: (month) => cubit.load(month: month),
                ),
                const SizedBox(height: SpendlySpacing.md),
                if (state.status == SettlementStatus.loading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                    child: LinearProgressIndicator(
                      semanticsLabel: 'Carregando o acerto',
                    ),
                  ),
                if (state.message != null) ...[
                  FormAlert(state.message!),
                  if (state.status == SettlementStatus.failed)
                    TextButton(
                      onPressed: cubit.load,
                      child: const Text('Tentar de novo'),
                    ),
                  const SizedBox(height: SpendlySpacing.md),
                ],
                if (settlement != null && !settlement.enabled)
                  _DisabledCard(
                    onEnable: () =>
                        SettlementSettingsPage.open(context, cubit: cubit),
                  ),
                if (settlement != null &&
                    settlement.enabled &&
                    settlement.members.length < 2)
                  const SpendlyCard(
                    child: Text(
                      'O acerto de contas precisa dos dois integrantes do casal. '
                      'Convide a outra pessoa em Conta compartilhada.',
                    ),
                  ),
                if (ready) ...[
                  _Hero(settlement: settlement, colorOf: _colorOf),
                  const SizedBox(height: SpendlySpacing.md),
                  for (final member in settlement.members) ...[
                    _MemberCard(
                      member: member,
                      color: _colorOf(settlement, member.person),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                  ],
                  SpendlyButton(
                    label: 'Registrar acerto',
                    icon: Icons.handshake_outlined,
                    expand: true,
                    onPressed: state.busy
                        ? null
                        : () => SettlementPaymentSheet.open(
                            context,
                            cubit: cubit,
                            settlement: settlement,
                          ),
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                  _ExpensesCard(
                    settlement: settlement,
                    colorOf: _colorOf,
                    showAll: _showAllExpenses,
                    limit: _visibleExpenses,
                    onToggle: () =>
                        setState(() => _showAllExpenses = !_showAllExpenses),
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  _PaymentsCard(settlement: settlement, busy: state.busy),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DisabledCard extends StatelessWidget {
  const _DisabledCard({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return SpendlyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O acerto de contas está desligado.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: SpendlySpacing.sm),
          const Text(
            'Nada foi apagado. Ao ligar de novo, os saldos e os acertos voltam.',
          ),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(label: 'Ligar o acerto', onPressed: onEnable),
        ],
      ),
    );
  }
}

String _ruleLabel(Settlement settlement) {
  final rule = settlement.rule;
  final since = rule.effectiveFrom == null
      ? ''
      : ' · em vigor desde ${ReferenceMonth.parse(rule.effectiveFrom!).shortLabel}';
  switch (rule.mode) {
    case SettlementRuleModeEnum.INCOME:
      return 'Proporcional à renda do mês$since';
    case SettlementRuleModeEnum.CUSTOM:
      if (settlement.members.length != 2) break;
      final [first, second] = settlement.members.toList();
      return 'Personalizado (${first.person.name.split(' ').first} '
          '${formatBasisPoints(first.shareBasisPoints)} · '
          '${second.person.name.split(' ').first} '
          '${formatBasisPoints(second.shareBasisPoints)})$since';
    default:
      break;
  }
  return 'Meio a meio (50/50)$since';
}

class _Hero extends StatelessWidget {
  const _Hero({required this.settlement, required this.colorOf});

  final Settlement settlement;
  final Color Function(Settlement, SettlementPerson) colorOf;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context).textTheme;
    final debtor = settlement.debtor;
    final creditor = settlement.creditor;
    final settled =
        settlement.owedCents == 0 || debtor == null || creditor == null;
    final headline = settled
        ? 'Tudo acertado'
        : '${debtor.name} deve ${formatBrl(settlement.owedCents)} a ${creditor.name}';
    return Semantics(
      container: true,
      label: 'Saldo do mês. $headline',
      child: Container(
        padding: const EdgeInsets.all(SpendlySpacing.xl),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SpendlySpacing.radiusLg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.primary, palette.secondary],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saldo de ${ReferenceMonth.parse(settlement.month).label.toLowerCase()}',
              style: theme.bodySmall?.copyWith(color: palette.onPrimary),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              headline,
              style: theme.headlineSmall?.copyWith(
                color: palette.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              'Regra deste mês: ${_ruleLabel(settlement)}',
              style: theme.bodySmall?.copyWith(color: palette.onPrimary),
            ),
            if (!settled) ...[
              const SizedBox(height: SpendlySpacing.md),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Avatar(person: debtor, color: colorOf(settlement, debtor)),
                    const SizedBox(width: SpendlySpacing.md),
                    Icon(Icons.arrow_forward, color: palette.onPrimary),
                    const SizedBox(width: SpendlySpacing.md),
                    _Avatar(
                      person: creditor,
                      color: colorOf(settlement, creditor),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.person, required this.color});

  final SettlementPerson person;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final name = person.name.trim();
    return CircleAvatar(
      radius: 18,
      backgroundColor: color,
      foregroundColor: Colors.white,
      child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, required this.color});

  final SettlementMember member;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context).textTheme;
    final balance = member.balanceCents;
    final badge = balance > 0
        ? 'A receber ${formatBrl(balance)}'
        : balance < 0
        ? 'A pagar ${formatBrl(-balance)}'
        : 'Em dia';
    final badgeColor = balance > 0
        ? palette.success
        : balance < 0
        ? palette.danger
        : palette.textSecondary;
    return SpendlyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(person: member.person, color: color),
              const SizedBox(width: SpendlySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.person.name, style: theme.titleSmall),
                    Text(
                      'participação ${formatBasisPoints(member.shareBasisPoints)}',
                      style: theme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(badge, style: theme.labelLarge?.copyWith(color: badgeColor)),
            ],
          ),
          const SizedBox(height: SpendlySpacing.md),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: 'Pagou no mês',
                  value: formatBrl(member.paidCents),
                ),
              ),
              const SizedBox(width: SpendlySpacing.sm),
              Expanded(
                child: _Figure(
                  label: 'Parte esperada',
                  value: formatBrl(member.shareCents),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(SpendlySpacing.md),
      decoration: BoxDecoration(
        color: palette.accentSurface,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          Text(value, style: theme.titleMedium),
        ],
      ),
    );
  }
}

class _ExpensesCard extends StatelessWidget {
  const _ExpensesCard({
    required this.settlement,
    required this.colorOf,
    required this.showAll,
    required this.limit,
    required this.onToggle,
  });

  final Settlement settlement;
  final Color Function(Settlement, SettlementPerson) colorOf;
  final bool showAll;
  final int limit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context).textTheme;
    final expenses = settlement.expenses.toList();
    final shown = showAll ? expenses : expenses.take(limit).toList();
    return SpendlyCard(
      title: 'Despesas do casal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (expenses.isEmpty)
            const Text('Nenhuma despesa do casal vence neste mês.'),
          for (final item in shown)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.description, style: theme.bodyLarge),
                        Text(
                          '${formatDate(item.date)} · ${item.categoryName}',
                          style: theme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatBrl(item.amountCents),
                        style: theme.titleSmall,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: colorOf(settlement, item.paidBy),
                          ),
                          const SizedBox(width: SpendlySpacing.xs),
                          Text(
                            '${item.paidBy.name.split(' ').first} pagou',
                            style: theme.bodySmall?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (expenses.length > limit)
            TextButton(
              onPressed: onToggle,
              child: Text(
                showAll ? 'Ver menos' : 'Ver as ${expenses.length} despesas',
              ),
            ),
        ],
      ),
    );
  }
}

class _PaymentsCard extends StatelessWidget {
  const _PaymentsCard({required this.settlement, required this.busy});

  final Settlement settlement;
  final bool busy;

  Future<void> _confirmRemoval(
    BuildContext context,
    SettlementPayment payment,
  ) async {
    final cubit = context.read<SettlementCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover acerto?'),
        content: Text(
          'O acerto de ${formatBrl(payment.amountCents)} deixa de abater o saldo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.removePayment(payment.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context).textTheme;
    final payments = settlement.payments.toList();
    return SpendlyCard(
      title: 'Histórico de acertos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (payments.isEmpty) const Text('Nenhum acerto registrado ainda.'),
          for (final payment in payments)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${payment.payer.name.split(' ').first} → '
                '${payment.receiver.name.split(' ').first}',
              ),
              subtitle: Text(
                [formatDate(payment.settledOn), ?payment.note].join(' · '),
                style: theme.bodySmall?.copyWith(color: palette.textSecondary),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatBrl(payment.amountCents), style: theme.titleSmall),
                  IconButton(
                    tooltip:
                        'Remover acerto de ${formatBrl(payment.amountCents)}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: busy
                        ? null
                        : () => _confirmRemoval(context, payment),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
