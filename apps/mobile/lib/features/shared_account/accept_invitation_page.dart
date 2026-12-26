import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/auth_validators.dart';
import 'accept_invitation_cubit.dart';

class AcceptInvitationPage extends StatelessWidget {
  const AcceptInvitationPage({super.key});

  /// Devolve `true` quando a pessoa aceitou e entrou no casal.
  static Future<bool?> open(BuildContext context) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AcceptInvitationPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AcceptInvitationCubit(context.read<SharedAccountRepository>()),
      child: const _AcceptView(),
    );
  }
}

class _AcceptView extends StatefulWidget {
  const _AcceptView();

  @override
  State<_AcceptView> createState() => _AcceptViewState();
}

class _AcceptViewState extends State<_AcceptView> {
  final _formKey = GlobalKey<FormState>();
  final _token = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  void _inspect() {
    if (_formKey.currentState!.validate()) {
      context.read<AcceptInvitationCubit>().inspect(_token.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AcceptInvitationCubit>().state;
    return BlocListener<AcceptInvitationCubit, AcceptInvitationState>(
      listenWhen: (previous, current) => previous.step != current.step,
      listener: (context, state) {
        if (state.step == AcceptStep.accepted) {
          Navigator.of(context).pop(true);
        } else if (state.step == AcceptStep.declined) {
          Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Aceitar convite do casal')),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SpendlySpacing.xl),
            child: state.step == AcceptStep.review
                ? _Review(state: state)
                : _EnterToken(
                    formKey: _formKey,
                    controller: _token,
                    state: state,
                    onSubmit: _inspect,
                  ),
          ),
        ),
      ),
    );
  }
}

class _EnterToken extends StatelessWidget {
  const _EnterToken({
    required this.formKey,
    required this.controller,
    required this.state,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final AcceptInvitationState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Cole o link ou o código que chegou no seu e-mail.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.palette.textSecondary),
          ),
          const SizedBox(height: SpendlySpacing.lg),
          if (state.message != null) ...[
            FormAlert(state.message!),
            const SizedBox(height: SpendlySpacing.lg),
          ],
          SpendlyTextField(
            label: 'Link ou código do convite',
            controller: controller,
            validator: AuthValidators.resetLinkOrCode,
            enabled: !state.busy,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: SpendlySpacing.xl),
          SpendlyButton(
            label: 'Ver convite',
            onPressed: onSubmit,
            loading: state.busy,
            expand: true,
          ),
        ],
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.state});

  final AcceptInvitationState state;

  static const _changes = [
    (Icons.swap_horiz, 'Aparece o seletor Pessoal / Casal no topo do app.'),
    (
      Icons.groups_outlined,
      'Vocês dois veem e editam as despesas, receitas e o orçamento do casal.',
    ),
    (Icons.lock_outline, 'Seus registros pessoais continuam só seus.'),
    (
      Icons.logout,
      'Você pode sair quando quiser. O que foi registrado no casal fica com '
          'quem permanece.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final preview = state.preview!;
    final expires = preview.expiresAt.toLocal();
    final cubit = context.read<AcceptInvitationCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${preview.invitedByName} convidou você para o perfil do casal',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: SpendlySpacing.xs),
        Text(
          'Válido até ${formatDate(Date(expires.year, expires.month, expires.day))}',
          style: textTheme.bodySmall?.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
        const SizedBox(height: SpendlySpacing.lg),
        Text('O que muda para você', style: textTheme.titleSmall),
        const SizedBox(height: SpendlySpacing.sm),
        for (final (icon, text) in _changes)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: context.palette.primary),
                const SizedBox(width: SpendlySpacing.md),
                Expanded(child: Text(text, style: textTheme.bodyMedium)),
              ],
            ),
          ),
        if (state.message != null) ...[
          const SizedBox(height: SpendlySpacing.md),
          FormAlert(state.message!),
        ],
        const SizedBox(height: SpendlySpacing.xl),
        SpendlyButton(
          label: 'Aceitar convite',
          icon: Icons.check,
          onPressed: cubit.accept,
          loading: state.busy,
          expand: true,
        ),
        const SizedBox(height: SpendlySpacing.sm),
        TextButton(
          onPressed: state.busy ? null : cubit.decline,
          child: const Text('Agora não'),
        ),
      ],
    );
  }
}
