import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';

class NoCoupleView extends StatelessWidget {
  const NoCoupleView({
    required this.onInvite,
    required this.onHaveInvitation,
    super.key,
  });

  final VoidCallback onInvite;
  final VoidCallback onHaveInvitation;

  static const _benefits = [
    (
      Icons.looks_one_outlined,
      'Cada despesa conta uma única vez no orçamento do casal',
    ),
    (Icons.visibility_outlined, 'Todos veem quem registrou cada despesa'),
    (Icons.logout, 'Qualquer um pode sair quando quiser'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(SpendlySpacing.xl),
      children: [
        Semantics(
          header: true,
          child: Text('Crie o perfil do casal', style: textTheme.titleLarge),
        ),
        const SizedBox(height: SpendlySpacing.sm),
        Text(
          'Registrem despesas, receitas e orçamento juntos, num lugar que os '
          'dois veem e editam. Seu perfil Pessoal continua só seu.',
          style: textTheme.bodyMedium?.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
        const SizedBox(height: SpendlySpacing.lg),
        for (final (icon, text) in _benefits)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: Row(
              children: [
                Icon(icon, size: 20, color: context.palette.primary),
                const SizedBox(width: SpendlySpacing.md),
                Expanded(child: Text(text, style: textTheme.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: SpendlySpacing.xl),
        SpendlyButton(
          label: 'Convidar por e-mail',
          icon: Icons.mail_outline,
          onPressed: onInvite,
          expand: true,
        ),
        const SizedBox(height: SpendlySpacing.sm),
        TextButton(
          onPressed: onHaveInvitation,
          child: const Text('Tenho um convite'),
        ),
      ],
    );
  }
}
