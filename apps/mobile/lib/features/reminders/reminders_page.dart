import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/reminders/reminder_scheduler.dart';
import '../../core/reminders/reminder_settings.dart';
import '../../core/reminders/reminder_store.dart';
import 'reminders_cubit.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const RemindersPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RemindersCubit(
        context.read<ReminderStore>(),
        context.read<ReminderScheduler>(),
      )..load(),
      child: const _RemindersView(),
    );
  }
}

class _RemindersView extends StatelessWidget {
  const _RemindersView();

  Future<void> _pickTime(
    BuildContext context,
    ReminderSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.hour, minute: settings.minute),
      helpText: 'Horário do lembrete',
    );
    if (picked != null && context.mounted) {
      await context.read<RemindersCubit>().setTime(picked.hour, picked.minute);
    }
  }

  Future<void> _pickReviewTime(
    BuildContext context,
    ReminderSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reviewHour,
        minute: settings.reviewMinute,
      ),
      helpText: 'Horário do aviso de revisão',
    );
    if (picked != null && context.mounted) {
      await context.read<RemindersCubit>().setReviewTime(
        picked.hour,
        picked.minute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RemindersCubit>().state;
    final settings = state.settings;
    final cubit = context.read<RemindersCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Lembretes')),
      body: SafeArea(
        top: false,
        child: !state.loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(SpendlySpacing.xl),
                children: [
                  if (state.permissionDenied) ...[
                    const FormAlert(
                      'A permissão de notificações está desligada. '
                      'Ative-a nas configurações do aparelho para receber lembretes.',
                    ),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  if (state.failed) ...[
                    const FormAlert(
                      'Não foi possível salvar o lembrete. Tente de novo.',
                    ),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Lembrar de registrar despesas'),
                    subtitle: const Text(
                      'Uma notificação neste aparelho, sem enviar nada para a internet.',
                    ),
                    value: settings.enabled,
                    onChanged: cubit.setEnabled,
                  ),
                  if (settings.enabled) ...[
                    const SizedBox(height: SpendlySpacing.md),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: const Text('Horário'),
                      subtitle: Text(settings.timeLabel),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(context, settings),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                    Text(
                      'Frequência',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: SpendlySpacing.sm),
                    Wrap(
                      spacing: SpendlySpacing.sm,
                      runSpacing: SpendlySpacing.sm,
                      children: [
                        for (final frequency in ReminderFrequency.values)
                          ChoicePill(
                            label: frequency.label,
                            selected: frequency == settings.frequency,
                            onSelected: () => cubit.setFrequency(frequency),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: SpendlySpacing.md),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.download_for_offline_outlined),
                    title: const Text('Aviso para revisar compras do banco'),
                    subtitle: Text(
                      '${settings.reviewTimeLabel}, só quando houver '
                      'compras para revisar',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pickReviewTime(context, settings),
                  ),
                ],
              ),
      ),
    );
  }
}
