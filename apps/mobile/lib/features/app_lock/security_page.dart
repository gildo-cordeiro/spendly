import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/app_lock/app_lock_settings.dart';
import 'app_lock_cubit.dart';

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const SecurityPage()));

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppLockCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Segurança')),
      body: BlocBuilder<AppLockCubit, AppLockState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(SpendlySpacing.xl),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pedir biometria ou PIN'),
              subtitle: const Text(
                'Usa a digital, o rosto ou o PIN do celular ao abrir o app. '
                'O Spendly não guarda nenhum PIN. Com a trava ligada, não dá para '
                'tirar captura de tela.',
              ),
              value: state.settings.enabled,
              onChanged: state.busy
                  ? null
                  : (on) => unawaited(on ? cubit.enable() : cubit.disable()),
            ),
            if (state.message != null)
              Padding(
                padding: const EdgeInsets.only(top: SpendlySpacing.sm),
                child: Text(
                  state.message!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (state.settings.enabled) ...[
              const SizedBox(height: SpendlySpacing.lg),
              Text(
                'Pedir de novo depois de',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: SpendlySpacing.sm),
              Wrap(
                spacing: SpendlySpacing.sm,
                runSpacing: SpendlySpacing.sm,
                children: [
                  for (final (timeout, label) in AppLockSettings.timeoutOptions)
                    ChoicePill(
                      label: label,
                      selected: timeout == state.settings.timeout,
                      onSelected: () => unawaited(cubit.setTimeout(timeout)),
                    ),
                ],
              ),
              const SizedBox(height: SpendlySpacing.sm),
              Text(
                'Tempo fora do app antes de pedir de novo.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
