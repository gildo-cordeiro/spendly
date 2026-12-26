import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../mascot/companion.dart';
import 'goal_form_page.dart';
import 'goal_page.dart';
import 'goal_progress.dart';
import 'goal_transfer_sheet.dart';
import 'goals_cubit.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const GoalsPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GoalsCubit(context.read<ExpenseRepository>())..load(),
      child: const GoalsView(),
    );
  }
}

class GoalsView extends StatelessWidget {
  const GoalsView({super.key});

  Future<void> _create(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final hasReserve = context.read<GoalsCubit>().state.active.any(
      (goal) => goal.emergencyReserve,
    );
    final message = await GoalFormPage.open(
      context,
      hasActiveReserve: hasReserve,
    );
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GoalsCubit>();
    final state = context.watch<GoalsCubit>().state;
    final active = state.active;
    final archived = state.archived;
    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: state.goals == null ? null : () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova meta'),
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
              if (state.status == GoalsStatus.loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: LinearProgressIndicator(
                    semanticsLabel: 'Carregando metas',
                  ),
                ),
              if (state.status == GoalsStatus.failed && state.message != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormAlert(state.message!),
                      TextButton(
                        onPressed: cubit.load,
                        child: const Text('Tentar de novo'),
                      ),
                    ],
                  ),
                ),
              if (state.goals != null && active.isEmpty) ...[
                const Center(
                  child: Companion(
                    key: ValueKey('companion'),
                    pose: 'acenando',
                    couplePose: 'planejando',
                  ),
                ),
                const EmptyState(
                  icon: Icons.savings_outlined,
                  message: 'Nenhuma meta ainda. Que tal criar a primeira?',
                ),
              ],
              if (active.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: Center(
                    child: Companion(
                      key: ValueKey('companion'),
                      pose: 'moeda',
                      couplePose: 'meta',
                      height: 96,
                    ),
                  ),
                ),
              for (final goal in active) _GoalCard(goal: goal),
              if (archived.isNotEmpty) ...[
                const SizedBox(height: SpendlySpacing.lg),
                Text(
                  'Arquivadas',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: SpendlySpacing.sm),
                for (final goal in archived) _GoalCard(goal: goal),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final Goal goal;

  Future<void> _transfer(
    BuildContext context, {
    required bool withdrawal,
  }) async {
    final repository = context.read<ExpenseRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await GoalTransferSheet.show(
      context,
      goal: goal,
      withdrawal: withdrawal,
    );
    if (result == null) return;
    String message;
    try {
      if (withdrawal) {
        await repository.withdrawFromGoal(
          goal.id,
          WithdrawalRequest(
            (b) => b
              ..amountCents = result.cents
              ..date = result.date
              ..note = result.note,
          ),
        );
        message = 'Valor retirado. O saldo do mês aumentou.';
      } else {
        await repository.contributeToGoal(
          goal.id,
          ContributionRequest(
            (b) => b
              ..amountCents = result.cents
              ..date = result.date,
          ),
        );
        message = 'Valor guardado. O saldo do mês foi reduzido.';
      }
    } on ApiFailure catch (failure) {
      message = failure.message;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
      child: SpendlyCard(
        onTap: () => GoalPage.open(context, goal: goal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (goal.emergencyReserve) ...[
                  const Icon(
                    Icons.shield_outlined,
                    semanticLabel: 'Reserva de emergência',
                  ),
                  const SizedBox(width: SpendlySpacing.sm),
                ],
                Expanded(
                  child: Text(
                    goal.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.sm),
            GoalProgress(goal: goal),
            if (!goal.archived) ...[
              const SizedBox(height: SpendlySpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _transfer(context, withdrawal: false),
                      icon: const Icon(Icons.add),
                      label: const Text('Guardar'),
                    ),
                  ),
                  const SizedBox(width: SpendlySpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: goal.savedCents <= 0
                          ? null
                          : () => _transfer(context, withdrawal: true),
                      icon: const Icon(Icons.remove),
                      label: const Text('Retirar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
