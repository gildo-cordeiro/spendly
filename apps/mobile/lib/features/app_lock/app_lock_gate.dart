import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../auth/session_cubit.dart';
import 'app_lock_cubit.dart';

/// Cobre o app com a tela de trava enquanto o aparelho não confirmar a
/// identidade. As telas abertas por notificação ou atalho ficam por baixo.
class AppLockGate extends StatefulWidget {
  const AppLockGate({required this.child, required this.onSignOut, super.key});

  final Widget child;
  final VoidCallback onSignOut;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = context.read<AppLockCubit>();
    switch (state) {
      case AppLifecycleState.paused:
        lock.appLeft();
      case AppLifecycleState.resumed:
        lock.appReturned();
      case AppLifecycleState.inactive ||
          AppLifecycleState.hidden ||
          AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionCubit, SessionState>(
      listenWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      listener: (context, state) {
        if (state is SignedOut) context.read<AppLockCubit>().sessionEnded();
      },
      child: BlocListener<AppLockCubit, AppLockState>(
        listenWhen: (previous, current) => !previous.locked && current.locked,
        listener: (_, _) => FocusManager.instance.primaryFocus?.unfocus(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            BlocBuilder<AppLockCubit, AppLockState>(
              buildWhen: (previous, current) =>
                  previous.locked != current.locked,
              builder: (context, state) => ExcludeSemantics(
                excluding: state.locked,
                child: widget.child,
              ),
            ),
            BlocBuilder<AppLockCubit, AppLockState>(
              buildWhen: (previous, current) =>
                  previous.locked != current.locked ||
                  previous.busy != current.busy ||
                  previous.message != current.message,
              builder: (context, state) {
                final signedOut =
                    context.watch<SessionCubit>().state is SignedOut;
                if (!state.locked || signedOut) return const SizedBox.shrink();
                return _LockScreen(
                  busy: state.busy,
                  message: state.message,
                  onSignOut: widget.onSignOut,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LockScreen extends StatefulWidget {
  const _LockScreen({
    required this.busy,
    required this.message,
    required this.onSignOut,
  });

  final bool busy;
  final String? message;
  final VoidCallback onSignOut;

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<AppLockCubit>().unlock());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      child: Material(
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(SpendlySpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                  Text('Spendly bloqueado', style: theme.textTheme.titleLarge),
                  const SizedBox(height: SpendlySpacing.sm),
                  Text(
                    widget.message ??
                        'Confirme que é você para ver suas finanças.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: SpendlySpacing.xl),
                  FilledButton(
                    onPressed: widget.busy
                        ? null
                        : () =>
                              unawaited(context.read<AppLockCubit>().unlock()),
                    child: const Text('Desbloquear'),
                  ),
                  TextButton(
                    onPressed: widget.onSignOut,
                    child: const Text('Sair da conta'),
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
