import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import 'auth_layout.dart';
import 'auth_validators.dart';
import 'forgot_password_cubit.dart';
import 'reset_password_page.dart';
import 'submission_state.dart';

/// Devolve, ao fechar, o aviso de senha redefinida quando o fluxo termina por aqui.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotPasswordCubit(context.read<AuthRepository>()),
      child: const ForgotPasswordView(),
    );
  }
}

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<ForgotPasswordCubit>().submit(_email.text.trim());
  }

  Future<void> _openReset() async {
    final notice = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ResetPasswordPage()),
    );
    if (notice == null || !mounted) {
      return;
    }
    Navigator.of(context).pop(notice);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ForgotPasswordCubit>().state;
    final enabled = !state.submitting;
    final requested = state.status == SubmissionStatus.succeeded;
    return AuthLayout(
      title: 'Esqueci minha senha',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (requested && state.message != null) ...[
              FormAlert(state.message!),
              const SizedBox(height: SpendlySpacing.lg),
            ] else if (state.status == SubmissionStatus.failed &&
                state.message != null) ...[
              FormAlert(state.message!),
              const SizedBox(height: SpendlySpacing.lg),
            ],
            SpendlyTextField(
              label: 'E-mail',
              controller: _email,
              validator: AuthValidators.email,
              errorText: state.fieldErrors['email'],
              enabled: enabled,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: requested ? 'Enviar de novo' : 'Enviar link',
              onPressed: _submit,
              loading: state.submitting,
              expand: true,
            ),
            const SizedBox(height: SpendlySpacing.md),
            TextButton(
              onPressed: enabled ? _openReset : null,
              child: const Text('Já tenho o link ou código'),
            ),
            TextButton(
              onPressed: enabled ? () => Navigator.of(context).pop() : null,
              child: const Text('Voltar para entrar'),
            ),
          ],
        ),
      ),
    );
  }
}
