import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import '../auth/auth_layout.dart';
import '../auth/auth_validators.dart';
import '../auth/session_cubit.dart';
import '../auth/submission_state.dart';
import 'account_edit_cubit.dart';

class MyDataPage extends StatelessWidget {
  const MyDataPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const MyDataPage()));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final user = session is SignedIn ? session.user : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Meus dados')),
      body: SafeArea(
        top: false,
        child: user == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(SpendlySpacing.xl),
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Nome'),
                    subtitle: Text(user.name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _edit(context, _NameSheet(name: user.name)),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.mail_outline),
                    title: const Text('E-mail'),
                    subtitle: Text(
                      user.emailVerified
                          ? '${user.email} · verificado'
                          : user.email,
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.key_outlined),
                    title: const Text('Senha'),
                    subtitle: const Text('••••••••••'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _edit(context, const _PasswordSheet()),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Widget sheet) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider(
        create: (context) => AccountEditCubit(context.read<AuthRepository>()),
        child: sheet,
      ),
    );
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.state,
    required this.children,
    required this.actionLabel,
    required this.onSubmit,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final SubmissionState state;
  final List<Widget> children;
  final String actionLabel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          SpendlySpacing.xl,
          0,
          SpendlySpacing.xl,
          SpendlySpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: SpendlySpacing.xs),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: SpendlySpacing.lg),
            if (state.status == SubmissionStatus.failed &&
                state.message != null) ...[
              FormAlert(state.message!),
              const SizedBox(height: SpendlySpacing.lg),
            ],
            ...children,
            const SizedBox(height: SpendlySpacing.xl),
            SpendlyButton(
              label: actionLabel,
              onPressed: onSubmit,
              loading: state.submitting,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.name});

  final String name;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AccountEditCubit>().rename(_name.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccountEditCubit, SubmissionState>(
      listenWhen: (_, current) => current.status == SubmissionStatus.succeeded,
      listener: (context, state) => Navigator.of(context).pop(state.message),
      builder: (context, state) => Form(
        key: _formKey,
        child: _SheetFrame(
          title: 'Editar nome',
          subtitle: 'Aparece para quem divide o casal com você',
          state: state,
          actionLabel: 'Salvar',
          onSubmit: _submit,
          children: [
            SpendlyTextField(
              label: 'Nome',
              controller: _name,
              validator: AuthValidators.name,
              errorText: state.fieldErrors['name'],
              enabled: !state.submitting,
              maxLength: 100,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.name],
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AccountEditCubit>().changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccountEditCubit, SubmissionState>(
      listenWhen: (_, current) => current.status == SubmissionStatus.succeeded,
      listener: (context, state) => Navigator.of(context).pop(state.message),
      builder: (context, state) {
        final enabled = !state.submitting;
        return Form(
          key: _formKey,
          child: _SheetFrame(
            title: 'Trocar senha',
            subtitle: 'Os outros aparelhos saem da conta depois da troca',
            state: state,
            actionLabel: 'Salvar senha',
            onSubmit: _submit,
            children: [
              PasswordField(
                label: 'Senha atual',
                controller: _current,
                validator: AuthValidators.currentPassword,
                errorText: state.fieldErrors['currentPassword'],
                enabled: enabled,
                autofillHints: const [AutofillHints.password],
              ),
              const SizedBox(height: SpendlySpacing.lg),
              PasswordField(
                label: 'Nova senha',
                controller: _next,
                validator: AuthValidators.newPassword,
                hint: 'Mínimo de 8 caracteres',
                errorText: state.fieldErrors['newPassword'],
                enabled: enabled,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: SpendlySpacing.lg),
              PasswordField(
                label: 'Confirmar nova senha',
                controller: _confirmation,
                validator: (value) =>
                    value == _next.text ? null : 'As senhas não são iguais.',
                enabled: enabled,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
