import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/couple_alerts/couple_alerts_repository.dart';
import '../../core/couple_alerts/couple_alerts_service.dart';
import '../../core/shared_account/shared_account_repository.dart';
import 'couple_alerts_cubit.dart';

class CoupleAlertsPage extends StatelessWidget {
  const CoupleAlertsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const CoupleAlertsPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CoupleAlertsCubit(
        context.read<CoupleAlertsRepository>(),
        context.read<CoupleAlertsService>(),
        context.read<SharedAccountRepository>(),
      )..load(),
      child: const _CoupleAlertsView(),
    );
  }
}

class _CoupleAlertsView extends StatelessWidget {
  const _CoupleAlertsView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CoupleAlertsCubit>();
    final state = cubit.state;
    final preferences = state.preferences;
    final hasCouple = state.hasCouple;
    final textTheme = Theme.of(context).textTheme;
    final wantsPush =
        preferences.enabled ||
        preferences.categoryLimits ||
        preferences.reserveYield;
    final active = wantsPush && state.permitted;
    return Scaffold(
      appBar: AppBar(title: const Text('Avisos')),
      body: SafeArea(
        top: false,
        child: !state.loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(SpendlySpacing.xl),
                children: [
                  if (!cubit.available) ...[
                    const FormAlert(
                      'Os avisos do casal não estão disponíveis nesta versão do app.',
                    ),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  if (state.message != null) ...[
                    FormAlert(state.message!),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  if (!hasCouple) ...[
                    const FormAlert(
                      'Convide seu par para receber avisos do perfil Casal.',
                    ),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Receber avisos do casal'),
                    subtitle: const Text(
                      'Quando seu par lançar algo no perfil Casal',
                    ),
                    value: preferences.enabled,
                    onChanged: cubit.available ? cubit.setEnabled : null,
                  ),
                  if (wantsPush && cubit.available && !state.permitted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton(
                          onPressed: cubit.allowNotifications,
                          child: const Text('Permitir notificações'),
                        ),
                      ),
                    ),
                  const SizedBox(height: SpendlySpacing.sm),
                  Text('Avisar quando', style: textTheme.titleSmall),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Nova despesa'),
                    value: preferences.expenses,
                    onChanged: preferences.enabled ? cubit.setExpenses : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Nova receita'),
                    value: preferences.incomes,
                    onChanged: preferences.enabled ? cubit.setIncomes : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Fatura marcada como paga'),
                    value: preferences.invoices,
                    onChanged: preferences.enabled ? cubit.setInvoices : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mostrar o valor no aviso'),
                    subtitle: const Text(
                      'Desligado: "Seu par lançou uma despesa"',
                    ),
                    value: preferences.showAmount,
                    onChanged: preferences.enabled ? cubit.setShowAmount : null,
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  Text('Limites de categoria', style: textTheme.titleSmall),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Avisar o limite da categoria'),
                    subtitle: const Text(
                      'Quando uma categoria com limite chegar a 80% ou estourar, '
                      'no perfil Pessoal ou no Casal',
                    ),
                    value: preferences.categoryLimits,
                    onChanged: cubit.available ? cubit.setCategoryLimits : null,
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  Text('Reserva de emergência', style: textTheme.titleSmall),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Avisar o rendimento da reserva'),
                    subtitle: const Text(
                      'Quando o Spendly lançar o rendimento do mês, para você '
                      'conferir com o saldo do banco',
                    ),
                    value: preferences.reserveYield,
                    onChanged: cubit.available ? cubit.setReserveYield : null,
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  if (active)
                    Text(
                      'Este aparelho está pronto para receber os avisos.',
                      style: textTheme.bodySmall,
                    ),
                  const SizedBox(height: SpendlySpacing.sm),
                  Text(
                    'Seus próprios lançamentos e tudo do perfil Pessoal não geram '
                    'aviso do casal.',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
      ),
    );
  }
}
