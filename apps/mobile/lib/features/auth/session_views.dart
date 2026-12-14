import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import 'session_cubit.dart';

class SessionRestoringView extends StatelessWidget {
  const SessionRestoringView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Semantics(
          label: 'Carregando sua sessão',
          child: const CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class SessionUnavailableView extends StatelessWidget {
  const SessionUnavailableView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyState(icon: Icons.cloud_off_outlined, message: message),
            SpendlyButton(label: 'Tentar de novo', onPressed: session.restore),
            const SizedBox(height: SpendlySpacing.md),
            TextButton(
              onPressed: session.signOut,
              child: const Text('Entrar com outra conta'),
            ),
          ],
        ),
      ),
    );
  }
}
