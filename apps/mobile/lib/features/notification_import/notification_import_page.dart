import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/notification_import/bank.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../expenses/expense_form_page.dart';
import '../incomes/income_form_page.dart';
import 'notification_import_cubit.dart';

class NotificationImportPage extends StatelessWidget {
  const NotificationImportPage({required this.service, super.key});

  final NotificationImportService service;

  static Future<void> open(
    BuildContext context,
    NotificationImportService service,
  ) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationImportPage(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationImportCubit(service)..load(),
      child: const _NotificationImportView(),
    );
  }
}

class _NotificationImportView extends StatelessWidget {
  const _NotificationImportView();

  Future<void> _register(BuildContext context, PurchaseDraft draft) async {
    final cubit = context.read<NotificationImportCubit>();
    final saved = draft.isIncome
        ? await IncomeFormPage.open(
            context,
            initialDate: draft.date.toDate(),
            draft: draft,
          )
        : await ExpenseFormPage.open(
            context,
            initialDate: draft.date.toDate(),
            draft: draft,
          );
    if (saved == true) {
      await cubit.dismiss(draft.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotificationImportCubit>().state;
    final cubit = context.read<NotificationImportCubit>();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Importar do banco')),
      body: !state.loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(SpendlySpacing.xl),
              children: [
                if (state.failed) ...[
                  const FormAlert('Não foi possível carregar. Tente de novo.'),
                  const SizedBox(height: SpendlySpacing.lg),
                ],
                Text(
                  'O Spendly lê as notificações de compra e de Pix recebido dos bancos que você '
                  'escolher e cria rascunhos para você confirmar. Tudo fica '
                  'neste aparelho. Só funciona com o app aberto ou em segundo '
                  'plano, e só no Android.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
                const SizedBox(height: SpendlySpacing.lg),
                if (!state.permitted)
                  SpendlyButton(
                    label: 'Liberar acesso às notificações',
                    icon: Icons.notifications_active_outlined,
                    expand: true,
                    onPressed: cubit.requestPermission,
                  )
                else
                  for (final bank in Bank.values)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(bank.label),
                      value: state.banks.contains(bank),
                      onChanged: (enabled) =>
                          cubit.toggleBank(bank, enabled: enabled),
                    ),
                const SizedBox(height: SpendlySpacing.xl),
                Text('Para revisar', style: textTheme.titleMedium),
                const SizedBox(height: SpendlySpacing.sm),
                if (state.pending.isEmpty)
                  Text(
                    'Nada para revisar.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  )
                else
                  for (final draft in state.pending)
                    ListTile(
                      key: ValueKey(draft.id),
                      contentPadding: EdgeInsets.zero,
                      leading: draft.isIncome
                          ? Icon(Icons.add, color: context.palette.success)
                          : null,
                      title: Text(draft.description),
                      subtitle: Text(
                        '${draft.bank.label} · '
                        '${formatDate(draft.date.toDate())}'
                        '${draft.isIncome ? ' · Receita' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            draft.isIncome
                                ? '+ ${formatBrl(draft.amountCents)}'
                                : formatBrl(draft.amountCents),
                            style: draft.isIncome
                                ? TextStyle(color: context.palette.success)
                                : null,
                          ),
                          IconButton(
                            tooltip: 'Descartar',
                            icon: const Icon(Icons.close),
                            onPressed: () => cubit.dismiss(draft.id),
                          ),
                        ],
                      ),
                      onTap: () => _register(context, draft),
                    ),
              ],
            ),
    );
  }
}
