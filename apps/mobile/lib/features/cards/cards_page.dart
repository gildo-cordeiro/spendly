import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../expenses/expense_labels.dart';
import 'card_form_page.dart';
import 'card_labels.dart';
import 'cards_cubit.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const CardsPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CardsCubit(context.read<ExpenseRepository>())..load(),
      child: const CardsView(),
    );
  }
}

class CardsView extends StatelessWidget {
  const CardsView({super.key});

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

  Future<void> _changeInvoice(BuildContext context, Card card) async {
    final current = ReferenceMonth.fromDate(DateTime.now());
    final months = [current.previous, current, current.next, current.next.next];
    final choice = await showDialog<(ReferenceMonth, bool)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Pagar fatura de ${card.name}'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              SpendlySpacing.lg,
              0,
              SpendlySpacing.lg,
              SpendlySpacing.sm,
            ),
            child: Text('Escolha o mês de vencimento da fatura.'),
          ),
          for (final option in months)
            ListTile(
              title: Text(option.label),
              subtitle: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop((option, true)),
                    child: const Text('Pagar'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop((option, false)),
                    child: const Text('Desfazer'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (choice == null || !context.mounted) {
      return;
    }
    final message = await context.read<CardsCubit>().setInvoicePaid(
      card,
      choice.$1,
      paid: choice.$2,
    );
    if (context.mounted) {
      _showMessage(context, message);
    }
  }

  Widget _tile(BuildContext context, Card card) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.credit_card_outlined,
        color: categoryColor(context, card.color),
      ),
      title: Text(cardLabel(card)),
      subtitle: Text(cardSchedule(card)),
      onTap: card.archived ? null : () => _openForm(context, card),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!card.archived)
            IconButton(
              tooltip: 'Pagar fatura ${card.name}',
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () => _changeInvoice(context, card),
            ),
          IconButton(
            tooltip: card.archived
                ? 'Reativar ${card.name}'
                : 'Arquivar ${card.name}',
            icon: Icon(
              card.archived ? Icons.unarchive_outlined : Icons.archive_outlined,
            ),
            onPressed: () =>
                _setArchived(context, card, archived: !card.archived),
          ),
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
      body: RefreshIndicator(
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
              'vencimento da fatura.',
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
    );
  }
}
