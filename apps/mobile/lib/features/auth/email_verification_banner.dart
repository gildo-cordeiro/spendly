import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/auth/auth_repository.dart';
import 'email_verification_cubit.dart';
import 'submission_state.dart';

/// Aviso de e-mail não confirmado. A confirmação é pelo link do e-mail, que abre a web.
class EmailVerificationBanner extends StatelessWidget {
  const EmailVerificationBanner({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          EmailVerificationCubit(context.read<AuthRepository>()),
      child: BlocConsumer<EmailVerificationCubit, SubmissionState>(
        listenWhen: (previous, current) => current.message != null,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!))),
        builder: (context, state) {
          final cubit = context.read<EmailVerificationCubit>();
          final idle = !state.submitting;
          return Material(
            color: context.palette.accentSurface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SpendlySpacing.lg,
                SpendlySpacing.md,
                SpendlySpacing.lg,
                SpendlySpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Confirme seu e-mail pelo link que enviamos para $email.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.palette.textPrimary),
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: SpendlySpacing.sm,
                    children: [
                      TextButton(
                        onPressed: idle ? () => cubit.resend(email) : null,
                        child: const Text('Reenviar e-mail'),
                      ),
                      TextButton(
                        onPressed: idle ? cubit.check : null,
                        child: const Text('Já confirmei'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
