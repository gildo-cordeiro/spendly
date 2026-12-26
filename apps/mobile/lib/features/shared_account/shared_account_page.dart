import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/shared_account/shared_account_repository.dart';
import 'invite_page.dart';
import 'shared_account_cubit.dart';

class SharedAccountPage extends StatelessWidget {
  const SharedAccountPage({super.key});

  /// Devolve `true` quando a pessoa saiu da conta.
  static Future<bool?> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const SharedAccountPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SharedAccountCubit(context.read<SharedAccountRepository>())..load(),
      child: const _SharedAccountView(),
    );
  }
}

class _SharedAccountView extends StatelessWidget {
  const _SharedAccountView();

  Future<void> _confirmLeave(BuildContext context) async {
    final cubit = context.read<SharedAccountCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sair do perfil do casal?'),
        content: const Text(
          'Você continua com o perfil Pessoal, sem perder nada, e deixa de ver '
          'o perfil Casal. Tudo que o casal registrou, inclusive por você, '
          'fica com a outra pessoa, que pode convidar alguém depois.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sair do casal'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final left = await cubit.leave();
    if (left && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SharedAccountCubit>().state;
    final cubit = context.read<SharedAccountCubit>();
    final textTheme = Theme.of(context).textTheme;
    final account = state.account;
    return Scaffold(
      appBar: AppBar(title: const Text('Conta compartilhada')),
      body: SafeArea(
        top: false,
        child: !state.loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(SpendlySpacing.xl),
                children: [
                  if (state.message != null) ...[
                    FormAlert(state.message!),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  if (account == null)
                    Text(
                      'Você não participa de uma conta compartilhada.',
                      style: textTheme.bodyMedium,
                    )
                  else ...[
                    Text(
                      'Pessoas · ${account.members.length} de 2',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: SpendlySpacing.xs),
                    Text(
                      'Os dois têm as mesmas permissões.',
                      style: textTheme.bodySmall?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                    for (final member in account.members)
                      _MemberTile(member: member),
                    for (final invitation in state.pending)
                      _PendingTile(
                        invitation: invitation,
                        busy: state.busy,
                        onResend: () => cubit.resend(invitation),
                        onCancel: () => cubit.cancel(invitation),
                      ),
                    if (account.members.length + state.pending.length < 2) ...[
                      const SizedBox(height: SpendlySpacing.md),
                      SpendlyButton(
                        label: 'Convidar por e-mail',
                        icon: Icons.mail_outline,
                        expand: true,
                        onPressed: state.busy
                            ? null
                            : () async {
                                final invited = await InvitePage.open(context);
                                if (invited == true) {
                                  await cubit.load();
                                }
                              },
                      ),
                    ],
                    const SizedBox(height: SpendlySpacing.xl),
                    Text(
                      'Sair do perfil do casal',
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: SpendlySpacing.xs),
                    Text(
                      'Qualquer pessoa pode sair quando quiser. Você mantém o '
                      'perfil Pessoal; os registros do casal ficam com quem '
                      'permanece.',
                      style: textTheme.bodySmall?.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: SpendlySpacing.md),
                    SpendlyButton.secondary(
                      label: 'Sair do casal',
                      icon: Icons.logout,
                      expand: true,
                      onPressed: state.busy
                          ? null
                          : () => _confirmLeave(context),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});

  final SharedAccountMember member;

  @override
  Widget build(BuildContext context) {
    final joined = member.joinedAt.toLocal();
    final name = member.name.trim();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: context.palette.accentSurface,
        foregroundColor: context.palette.onAccentSurface,
        child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
      ),
      title: Text(member.name),
      subtitle: Text(
        'No casal desde ${formatDate(Date(joined.year, joined.month, joined.day))}',
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({
    required this.invitation,
    required this.busy,
    required this.onResend,
    required this.onCancel,
  });

  final SharedAccountInvitation invitation;
  final bool busy;
  final VoidCallback onResend;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.mail_outline)),
          title: Text(invitation.email),
          subtitle: const Text('Convite pendente'),
        ),
        Wrap(
          spacing: SpendlySpacing.sm,
          children: [
            TextButton(
              onPressed: busy ? null : onResend,
              child: const Text('Reenviar convite'),
            ),
            TextButton(
              onPressed: busy ? null : onCancel,
              child: const Text('Cancelar convite'),
            ),
          ],
        ),
      ],
    );
  }
}
