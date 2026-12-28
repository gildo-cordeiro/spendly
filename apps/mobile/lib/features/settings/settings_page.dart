import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme_mode_cubit.dart';
import '../../app/ui/ui.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../account/my_data_page.dart';
import '../app_lock/app_lock_cubit.dart';
import '../couple_alerts/couple_alerts_page.dart';
import '../mascot/mascot_page.dart';
import '../notification_import/notification_import_page.dart';
import '../reminders/reminders_page.dart';
import 'salary_days_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.onOpenSharedAccount,
    this.onOpenSettlement,
    this.notificationImport,
    this.salaryDays = false,
    super.key,
  });

  final VoidCallback onOpenSharedAccount;
  final VoidCallback? onOpenSettlement;
  final NotificationImportService? notificationImport;
  final bool salaryDays;

  static Future<void> open(
    BuildContext context, {
    required VoidCallback onOpenSharedAccount,
    VoidCallback? onOpenSettlement,
    NotificationImportService? notificationImport,
    bool salaryDays = false,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          onOpenSharedAccount: onOpenSharedAccount,
          onOpenSettlement: onOpenSettlement,
          notificationImport: notificationImport,
          salaryDays: salaryDays,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = notificationImport;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(SpendlySpacing.xl),
          children: [
            const _SectionTitle('Conta'),
            _SettingsTile(
              icon: Icons.person_outline,
              title: 'Meus dados',
              onTap: () => MyDataPage.open(context),
            ),
            const _SectionTitle('Casal'),
            _SettingsTile(
              icon: Icons.favorite_border,
              title: 'Conta compartilhada',
              onTap: onOpenSharedAccount,
            ),
            if (onOpenSettlement != null)
              _SettingsTile(
                icon: Icons.handshake_outlined,
                title: 'Acerto de contas',
                onTap: onOpenSettlement!,
              ),
            const _SectionTitle('Preferências'),
            const AppearancePicker(),
            const SizedBox(height: SpendlySpacing.md),
            _SettingsTile(
              icon: Icons.pets_outlined,
              title: 'Meu mascote',
              onTap: () => MascotPage.open(context),
            ),
            _SettingsTile(
              icon: Icons.notifications_outlined,
              title: 'Lembretes',
              onTap: () => RemindersPage.open(context),
            ),
            _SettingsTile(
              icon: Icons.notifications_none,
              title: 'Avisos',
              onTap: () => CoupleAlertsPage.open(context),
            ),
            if (salaryDays)
              _SettingsTile(
                icon: Icons.event_outlined,
                title: 'Dias de salário',
                onTap: () => SalaryDaysPage.open(context),
              ),
            const _SectionTitle('Segurança e dados'),
            const _AppLockSwitch(),
            if (service != null)
              _SettingsTile(
                icon: Icons.download_for_offline_outlined,
                title: 'Importar do banco',
                onTap: () => NotificationImportPage.open(context, service),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: SpendlySpacing.lg,
        bottom: SpendlySpacing.xs,
      ),
      child: Semantics(
        header: true,
        label: title,
        excludeSemantics: true,
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class AppearancePicker extends StatelessWidget {
  const AppearancePicker({super.key});

  static const _options = [
    (ThemeMode.system, 'Automático', Icons.brightness_auto_outlined),
    (ThemeMode.light, 'Claro', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Escuro', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<ThemeModeCubit>().state;
    return Semantics(
      container: true,
      label: 'Aparência',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              'Aparência',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            runSpacing: SpendlySpacing.sm,
            children: [
              for (final (mode, label, icon) in _options)
                ChoicePill(
                  label: label,
                  icon: icon,
                  selected: mode == selected,
                  onSelected: () => context.read<ThemeModeCubit>().select(mode),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppLockSwitch extends StatelessWidget {
  const _AppLockSwitch();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppLockCubit>();
    return BlocBuilder<AppLockCubit, AppLockState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Pedir biometria ou PIN'),
            subtitle: const Text(
              'Usa a digital, o rosto ou o PIN do celular ao abrir o app e '
              'ao voltar depois de 5 minutos fora. O Spendly não guarda nenhum '
              'PIN.',
            ),
            value: state.settings.enabled,
            onChanged: state.busy
                ? null
                : (on) => unawaited(on ? cubit.enable() : cubit.disable()),
          ),
          if (state.message != null)
            Text(
              state.message!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}
