import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import 'auth_layout.dart';
import 'auth_validators.dart';
import 'register_cubit.dart';
import 'submission_state.dart';

/// Devolve, ao fechar, o aviso para a tela de login quando a conta foi criada mas o login
/// automático falhou.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(context.read<AuthRepository>()),
      child: const RegisterView(),
    );
  }
}

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    TextInput.finishAutofillContext();
    context.read<RegisterCubit>().submit(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, SubmissionState>(
      listenWhen: (previous, current) =>
          current.status == SubmissionStatus.succeeded &&
          current.message != null,
      listener: (context, state) => Navigator.of(context).pop(state.message),
      builder: (context, state) {
        final enabled = !state.submitting;
        return AuthLayout(
          title: 'Criar conta',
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
                    label: 'Nome',
                    controller: _name,
                    validator: AuthValidators.name,
                    errorText: state.fieldErrors['name'],
                    enabled: enabled,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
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
                    validator: AuthValidators.newPassword,
                    hint: 'Mínimo de 8 caracteres',
                    errorText: state.fieldErrors['password'],
                    enabled: enabled,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: _submit,
                  ),
                  const SizedBox(height: SpendlySpacing.xl),
                  SpendlyButton(
                    label: 'Criar conta',
                    onPressed: _submit,
                    loading: state.submitting,
                    expand: true,
                  ),
                  const SizedBox(height: SpendlySpacing.md),
                  TextButton(
                    onPressed: enabled
                        ? () => Navigator.of(context).pop()
                        : null,
                    child: const Text('Já tem conta? Entrar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
