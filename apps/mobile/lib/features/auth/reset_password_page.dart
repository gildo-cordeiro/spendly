import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import 'auth_layout.dart';
import 'auth_validators.dart';
import 'reset_password_cubit.dart';
import 'submission_state.dart';

/// Devolve, ao fechar, o aviso de senha redefinida.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResetPasswordCubit(context.read<AuthRepository>()),
      child: const ResetPasswordView(),
    );
  }
}

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _linkOrCode = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _linkOrCode.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<ResetPasswordCubit>().submit(
      linkOrCode: _linkOrCode.text,
      newPassword: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResetPasswordCubit, SubmissionState>(
      listenWhen: (previous, current) =>
          current.status == SubmissionStatus.succeeded &&
          current.message != null,
      listener: (context, state) => Navigator.of(context).pop(state.message),
      builder: (context, state) {
        final enabled = !state.submitting;
        return AuthLayout(
          title: 'Redefinir senha',
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == SubmissionStatus.failed &&
                    state.message != null) ...[
                  FormAlert(state.message!),
                  const SizedBox(height: SpendlySpacing.lg),
                ],
                SpendlyTextField(
                  label: 'Link ou código do e-mail',
                  hint: 'Cole aqui o que veio no e-mail',
                  controller: _linkOrCode,
                  validator: AuthValidators.resetLinkOrCode,
                  errorText: state.fieldErrors['token'],
                  enabled: enabled,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: SpendlySpacing.lg),
                PasswordField(
                  label: 'Nova senha',
                  controller: _password,
                  validator: AuthValidators.newPassword,
                  hint: 'Mínimo de 8 caracteres',
                  errorText: state.fieldErrors['newPassword'],
                  enabled: enabled,
                  autofillHints: const [AutofillHints.newPassword],
                  onSubmitted: _submit,
                ),
                const SizedBox(height: SpendlySpacing.xl),
                SpendlyButton(
                  label: 'Redefinir senha',
                  onPressed: _submit,
                  loading: state.submitting,
                  expand: true,
                ),
                const SizedBox(height: SpendlySpacing.md),
                TextButton(
                  onPressed: enabled ? () => Navigator.of(context).pop() : null,
                  child: const Text('Voltar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
