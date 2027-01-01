import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/money_format.dart';
import '../expenses/expense_labels.dart';
import 'card_form_page.dart';
import 'card_invoice_page.dart';
import 'card_labels.dart';
import 'cards_cubit.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({this.now = DateTime.now, super.key});

  final DateTime Function() now;

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const CardsPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CardsCubit(context.read<ExpenseRepository>())..load(),
      child: CardsView(now: now),
    );
  }
}

class CardsView extends StatelessWidget {
  const CardsView({required this.now, super.key});

  final DateTime Function() now;

  void _showMessage(BuildContext context, String? message) {
    if (message == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm(BuildContext context, [Card? card]) async {
    final message = await CardFormPage.open(context, card: card);
    if (context.mounted) {
      _showMessage(context, message);
    }
  }

  Future<void> _setArchived(
    BuildContext context,
    Card card, {
    required bool archived,
  }) async {
    final message = await context.read<CardsCubit>().setArchived(
      card,
      archived: archived,
    );
    if (context.mounted) {
      _showMessage(context, message);
    }
  }

  Future<void> _setInvoicePaid(
    BuildContext context,
    Card card,
    CardInvoiceSummary invoice, {
    required bool paid,
  }) async {
    final month = ReferenceMonth.parse(invoice.month);
    if (paid) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Pagar fatura de ${month.label}?'),
          content: Text(
            'Marcar a fatura de ${card.name} (${formatBrl(invoice.amountCents)}) '
            'como paga?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) {
        return;
      }
    }
    final message = await context.read<CardsCubit>().setInvoicePaid(
      card,
      invoice,
      paid: paid,
    );
    if (context.mounted) {
      _showMessage(context, message);
    }
  }

  Widget _paidInvoice(
    BuildContext context,
    Card card,
    CardInvoiceSummary invoice,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final month = ReferenceMonth.parse(invoice.month).shortLabel;
    final amount = formatBrl(invoice.amountCents).replaceAll(' ', '\u00A0');
    return Row(
      children: [
        Icon(Icons.check_circle_outline, size: 18, color: palette.success),
        const SizedBox(width: SpendlySpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
              children: [
                TextSpan(
                  text: '${month[0].toUpperCase()}${month.substring(1)}',
                ),
                const TextSpan(text: ' · paga · '),
                TextSpan(
                  text: amount,
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: () => _setInvoicePaid(context, card, invoice, paid: false),
          child: const Text('Desfazer'),
        ),
      ],
    );
  }

  Widget _openInvoice(
    BuildContext context,
    Card card,
    CardInvoiceSummary invoice,
  ) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final month = ReferenceMonth.parse(invoice.month);
    final due = invoice.dueDate;
    final dueLabel =
        '${due.day.toString().padLeft(2, '0')}/'
        '${due.month.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    final overdue = DateTime(
      due.year,
      due.month,
      due.day,
    ).isBefore(DateTime(now.year, now.month, now.day));
    final highlight = overdue ? palette.danger : palette.textPrimary;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fatura ${month.shortLabel} · '
                '${overdue ? 'venceu' : 'vence'} $dueLabel',
                style: textTheme.bodySmall?.copyWith(
                  color: overdue ? palette.danger : palette.textSecondary,
                  fontWeight: overdue ? FontWeight.w600 : null,
                ),
              ),
              Text(
                formatBrl(invoice.amountCents),
                softWrap: false,
                style: textTheme.titleLarge?.copyWith(
                  color: highlight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: SpendlySpacing.md),
        FilledButton(
          onPressed: () => _setInvoicePaid(context, card, invoice, paid: true),
          child: const Text('Pagar'),
        ),
      ],
    );
  }

  Widget _scheduleChip(BuildContext context, String label) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SpendlySpacing.md,
        vertical: SpendlySpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.accentSurface,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusPill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: palette.onAccentSurface),
      ),
    );
  }

  Widget _tile(BuildContext context, Card card) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final accent = categoryColor(context, card.color);
    final invoices = card.archived
        ? const <CardInvoiceSummary>[]
        : context.watch<CardsCubit>().state.invoicesOf(card, now());
    final divider = Divider(
      height: SpendlySpacing.lg * 2,
      color: palette.border,
    );
    return SpendlyCard(
      padding: const EdgeInsets.all(SpendlySpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
            onTap: card.archived
                ? null
                : () => CardInvoicePage.open(context, card),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(
                      SpendlySpacing.radiusSm,
                    ),
                  ),
                  child: Icon(Icons.credit_card_outlined, color: accent),
                ),
                const SizedBox(width: SpendlySpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cardLabel(card), style: textTheme.titleSmall),
                      Text(
                        cardBrandLabels[card.brand.name] ?? card.brand.name,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (card.archived)
                  IconButton(
                    tooltip: 'Reativar ${card.name}',
                    icon: const Icon(Icons.unarchive_outlined),
                    onPressed: () =>
                        _setArchived(context, card, archived: false),
                  )
                else
                  Icon(Icons.chevron_right, color: palette.textSecondary),
              ],
            ),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            runSpacing: SpendlySpacing.xs,
            children: [
              _scheduleChip(context, 'Fecha dia ${card.closingDay}'),
              _scheduleChip(context, 'Vence dia ${card.dueDay}'),
            ],
          ),
          for (final invoice in invoices) ...[
            divider,
            invoice.paid
                ? _paidInvoice(context, card, invoice)
                : _openInvoice(context, card, invoice),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CardsCubit>();
    final state = context.watch<CardsCubit>().state;
    final archived = state.archived;
    return Scaffold(
      appBar: AppBar(title: const Text('Cartões')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: state.cards == null ? null : () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo cartão'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SpendlySpacing.lg,
              SpendlySpacing.md,
              SpendlySpacing.lg,
              SpendlySpacing.xxl * 3,
            ),
            children: [
              Text(
                'Cadastre seus cartões de crédito para as parcelas caírem no '
                'vencimento da fatura. Toque em um cartão para ver as faturas.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.textSecondary),
              ),
              const SizedBox(height: SpendlySpacing.md),
              if (state.status == CardsStatus.loading)
                const LinearProgressIndicator(
                  semanticsLabel: 'Carregando cartões',
                ),
              if (state.status == CardsStatus.failed &&
                  state.message != null) ...[
                FormAlert(state.message!),
                TextButton(
                  onPressed: cubit.load,
                  child: const Text('Tentar de novo'),
                ),
              ],
              if (state.cards != null && state.active.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: SpendlySpacing.lg),
                  child: Text('Nenhum cartão cadastrado.'),
                ),
              for (final card in state.active) _tile(context, card),
              if (archived.isNotEmpty)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('Arquivados (${archived.length})'),
                  children: [for (final card in archived) _tile(context, card)],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
