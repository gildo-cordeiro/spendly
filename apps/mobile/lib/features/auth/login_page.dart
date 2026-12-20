import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import 'auth_layout.dart';
import 'auth_validators.dart';
import 'forgot_password_page.dart';
import 'login_cubit.dart';
import 'register_page.dart';
import 'submission_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read<AuthRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    TextInput.finishAutofillContext();
    context.read<LoginCubit>().submit(
      email: _email.text.trim(),
      password: _password.text,
    );
  }

  Future<void> _openRegister() => _openForNotice(const RegisterPage());

  Future<void> _openForgotPassword() =>
      _openForNotice(const ForgotPasswordPage());

  Future<void> _openForNotice(Widget page) async {
    final notice = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => page));
    if (notice == null || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(notice)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    final enabled = !state.submitting;
    return AuthLayout(
      title: 'Entrar',
      child: AutofillGroup(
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
                label: 'E-mail',
                controller: _email,
                validator: AuthValidators.email,
                errorText: state.fieldErrors['email'],
                enabled: enabled,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: SpendlySpacing.lg),
              PasswordField(
                controller: _password,
                validator: AuthValidators.currentPassword,
                errorText: state.fieldErrors['password'],
                enabled: enabled,
                autofillHints: const [AutofillHints.password],
                onSubmitted: _submit,
              ),
              const SizedBox(height: SpendlySpacing.xl),
              SpendlyButton(
                label: 'Entrar',
                onPressed: _submit,
                loading: state.submitting,
                expand: true,
              ),
              const SizedBox(height: SpendlySpacing.md),
              TextButton(
                onPressed: enabled ? _openForgotPassword : null,
                child: const Text('Esqueci minha senha'),
              ),
              TextButton(
                onPressed: enabled ? _openRegister : null,
                child: const Text('Não tem conta? Criar conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
