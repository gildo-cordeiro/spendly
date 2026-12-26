import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/auth_validators.dart';
import '../auth/submission_state.dart';
import 'invite_cubit.dart';

class InvitePage extends StatelessWidget {
  const InvitePage({super.key});

  /// Devolve `true` quando o convite foi enviado.
  static Future<bool?> open(BuildContext context) {
    return Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const InvitePage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InviteCubit(context.read<SharedAccountRepository>()),
      child: const _InviteView(),
    );
  }
}

class _InviteView extends StatefulWidget {
  const _InviteView();

  @override
  State<_InviteView> createState() => _InviteViewState();
}

class _InviteViewState extends State<_InviteView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<InviteCubit>().submit(_email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InviteCubit>().state;
    final textTheme = Theme.of(context).textTheme;
    return BlocListener<InviteCubit, SubmissionState>(
      listener: (context, state) {
        if (state.status == SubmissionStatus.succeeded) {
          Navigator.of(context).pop(true);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Convidar por e-mail')),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SpendlySpacing.xl),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'A pessoa recebe um link para aceitar. O perfil do casal tem no '
                    'máximo 2 pessoas, e vocês dois terão as mesmas permissões.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                  if (state.status == SubmissionStatus.failed &&
                      state.message != null) ...[
                    FormAlert(state.message!),
                    const SizedBox(height: SpendlySpacing.lg),
                  ],
                  SpendlyTextField(
                    label: 'E-mail de quem vai entrar',
                    controller: _email,
                    validator: AuthValidators.email,
                    errorText: state.fieldErrors['email'],
                    enabled: !state.submitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  Text(
                    'Seus dados pessoais não são compartilhados. Só o que for '
                    'registrado no perfil Casal.',
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: SpendlySpacing.xl),
                  SpendlyButton(
                    label: 'Enviar convite',
                    icon: Icons.send_outlined,
                    onPressed: _submit,
                    loading: state.submitting,
                    expand: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
