import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import 'card_form_page.dart';
import 'card_invoice_cubit.dart';
import 'card_labels.dart';

enum _CardAction { edit, archive }

class CardInvoicePage extends StatelessWidget {
  const CardInvoicePage({required this.cardId, this.month, super.key});

  final String cardId;
  final ReferenceMonth? month;

  static Future<void> open(BuildContext context, Card card) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => CardInvoicePage(cardId: card.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CardInvoiceCubit(
        context.read<ExpenseRepository>(),
        cardId: cardId,
        month: month,
      )..load(),
      child: const CardInvoiceView(),
    );
  }
}

class CardInvoiceView extends StatelessWidget {
  const CardInvoiceView({super.key});

  void _showMessage(BuildContext context, String? message) {
    if (message == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setPaid(BuildContext context, {required bool paid}) async {
    final cubit = context.read<CardInvoiceCubit>();
    final state = cubit.state;
    if (paid) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Pagar fatura de ${state.month?.label}?'),
          content: Text(
            'Marcar a fatura de ${state.card?.name} '
            '(${formatBrl(state.invoice?.amountCents ?? 0)}) como paga?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) {
        return;
      }
    }
    final message = await cubit.setPaid(paid: paid);
    if (context.mounted) {
      _showMessage(context, message);
    }
  }

  Future<void> _onAction(BuildContext context, _CardAction action) async {
    final cubit = context.read<CardInvoiceCubit>();
    final card = cubit.state.card;
    if (card == null) {
      return;
    }
    switch (action) {
      case _CardAction.edit:
        final message = await CardFormPage.open(context, card: card);
        if (context.mounted) {
          _showMessage(context, message);
        }
      case _CardAction.archive:
        final message = await cubit.setArchived(card, archived: !card.archived);
        if (context.mounted) {
          _showMessage(context, message);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CardInvoiceCubit>().state;
    final card = state.card;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fatura'),
        actions: [
          if (card != null)
            PopupMenuButton<_CardAction>(
              tooltip: 'Opções do cartão',
              onSelected: (action) => _onAction(context, action),
              itemBuilder: (_) => [
                if (!card.archived)
                  const PopupMenuItem(
                    value: _CardAction.edit,
                    child: Text('Editar cartão'),
                  ),
                PopupMenuItem(
                  value: _CardAction.archive,
                  child: Text(
                    card.archived ? 'Reativar cartão' : 'Arquivar cartão',
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: context.read<CardInvoiceCubit>().load,
          child: _body(context, state),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, CardInvoiceState state) {
    final cubit = context.read<CardInvoiceCubit>();
    final invoice = state.invoice;
    final month = state.month;
    final purchases = sortPurchases(
      invoice?.purchases ?? const <CardInvoicePurchase>[],
      state.sort,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.md,
        SpendlySpacing.lg,
        SpendlySpacing.xxl,
      ),
      children: [
        if (state.active.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
            child: Wrap(
              spacing: SpendlySpacing.sm,
              runSpacing: SpendlySpacing.sm,
              children: [
                for (final card in state.active)
                  ChoicePill(
                    label: card.name,
                    selected: card.id == state.cardId,
                    onSelected: () => cubit.selectCard(card),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            IconButton(
              tooltip: 'Fatura do mês anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: month == null ? null : cubit.previousMonth,
            ),
            Expanded(
              child: Text(
                month?.label ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Fatura do próximo mês',
              icon: const Icon(Icons.chevron_right),
              onPressed: month == null ? null : cubit.nextMonth,
            ),
          ],
        ),
        const SizedBox(height: SpendlySpacing.sm),
        if (state.status == CardInvoiceStatus.loading)
          const LinearProgressIndicator(semanticsLabel: 'Carregando fatura'),
        if (state.status == CardInvoiceStatus.failed &&
            state.message != null) ...[
          FormAlert(state.message!),
          TextButton(
            onPressed: cubit.load,
            child: const Text('Tentar de novo'),
          ),
        ],
        if (invoice != null && state.card != null) ...[
          _summary(context, state.card!, invoice),
          const SizedBox(height: SpendlySpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Compras',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.swap_vert, size: 18),
                label: Text(state.sort.shortLabel),
                tooltip: 'Ordenar compras',
                onPressed: () => _chooseSort(context, state.sort),
              ),
            ],
          ),
          if (purchases.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.lg),
              child: Text(
                'Nenhuma compra nesta fatura.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.textSecondary),
              ),
            ),
          for (final purchase in purchases) _purchase(context, purchase),
        ],
      ],
    );
  }

  Widget _statusBadge(
    BuildContext context,
    CardInvoiceDetailStatusEnum status,
  ) {
    final palette = context.palette;
    final (label, color) = switch (status) {
      CardInvoiceDetailStatusEnum.PAID => ('Paga', palette.success),
      CardInvoiceDetailStatusEnum.CLOSED => (
        'Fechada',
        palette.onAccentSurface,
      ),
      _ => ('Aberta', palette.warning),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SpendlySpacing.md,
        vertical: SpendlySpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusPill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  // Fortaleza não tem horário de verão: UTC-3 o ano todo.
  DateTime _inFortaleza(DateTime instant) =>
      instant.toUtc().subtract(const Duration(hours: 3));

  String _dayOf(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}';

  String _day(Date date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}';

  Widget _summary(BuildContext context, Card card, CardInvoiceDetail invoice) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final paid = invoice.status == CardInvoiceDetailStatusEnum.PAID;
    final count = invoice.purchases.length;
    return SpendlyCard(
      padding: const EdgeInsets.all(SpendlySpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(cardLabel(card), style: textTheme.titleSmall),
              ),
              _statusBadge(context, invoice.status),
            ],
          ),
          Text(
            'Fecha ${_day(invoice.closingDate)} · vence ${_day(invoice.dueDate)}',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          const Divider(height: SpendlySpacing.lg * 2),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total da fatura · $count '
                      '${count == 1 ? 'compra' : 'compras'}',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    Text(
                      formatBrl(invoice.amountCents),
                      softWrap: false,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SpendlySpacing.md),
              if (paid)
                TextButton(
                  onPressed: () => _setPaid(context, paid: false),
                  child: const Text('Desfazer'),
                )
              else
                FilledButton(
                  onPressed: count == 0
                      ? null
                      : () => _setPaid(context, paid: true),
                  child: const Text('Pagar'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _chooseSort(BuildContext context, PurchaseSort current) async {
    final cubit = context.read<CardInvoiceCubit>();
    final chosen = await showModalBottomSheet<PurchaseSort>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SpendlySpacing.lg,
                  vertical: SpendlySpacing.sm,
                ),
                child: Text(
                  'Ordenar compras por',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final option in PurchaseSort.values)
                ListTile(
                  title: Text(option.title),
                  subtitle: option.subtitle == null
                      ? null
                      : Text(
                          option == PurchaseSort.registered
                              ? '${option.subtitle} (padrão)'
                              : option.subtitle!,
                        ),
                  selected: option == current,
                  trailing: option == current ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(sheetContext).pop(option),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      cubit.setSort(chosen);
    }
  }

  Widget _purchase(BuildContext context, CardInvoicePurchase purchase) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final installment = purchase.installmentCount > 1
        ? ' · parcela ${purchase.installmentNumber}/${purchase.installmentCount}'
        : '';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(purchase.description, style: textTheme.bodyMedium),
                Text(
                  'Lançada ${_dayOf(_inFortaleza(purchase.registeredAt))} · '
                  'compra ${_day(purchase.date)}$installment',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: SpendlySpacing.md),
          Text(
            formatBrl(purchase.amountCents),
            softWrap: false,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
