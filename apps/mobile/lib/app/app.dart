import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/auth_repository.dart';
import '../core/date/reference_month.dart';
import '../core/expenses/expense_repository.dart';
import '../core/preferences/theme_mode_store.dart';
import '../features/auth/login_page.dart';
import '../features/auth/session_cubit.dart';
import '../features/auth/session_views.dart';
import 'home/home_shell.dart';
import 'theme/spendly_theme.dart';
import 'theme/theme_mode_cubit.dart';

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({
    required this.initialMonth,
    required this.authRepository,
    required this.themeModeStore,
    this.initialThemeMode = ThemeMode.system,
    super.key,
  });

  final ReferenceMonth initialMonth;
  final AuthRepository authRepository;
  final ThemeModeStore themeModeStore;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider(
          create: (_) => ExpenseRepository(authRepository),
          dispose: (repository) => repository.dispose(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SessionCubit(authRepository)..restore()),
          BlocProvider(
            create: (_) => ThemeModeCubit(themeModeStore, initialThemeMode),
          ),
        ],
        child: _SpendlyView(initialMonth: initialMonth),
      ),
    );
  }
}

class _SpendlyView extends StatefulWidget {
  const _SpendlyView({required this.initialMonth});

  final ReferenceMonth initialMonth;

  @override
  State<_SpendlyView> createState() => _SpendlyViewState();
}

class _SpendlyViewState extends State<_SpendlyView> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spendly',
      debugShowCheckedModeBanner: false,
      theme: SpendlyTheme.light(),
      darkTheme: SpendlyTheme.dark(),
      themeMode: context.watch<ThemeModeCubit>().state,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      navigatorKey: _navigatorKey,
      builder: (context, child) => BlocListener<SessionCubit, SessionState>(
        listenWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        listener: (_, _) =>
            _navigatorKey.currentState?.popUntil((route) => route.isFirst),
        child: child,
      ),
      home: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, state) => switch (state) {
          SessionRestoring() => const SessionRestoringView(),
          SessionUnavailable(:final message) => SessionUnavailableView(
            message: message,
          ),
          SignedOut() => const LoginPage(),
          SignedIn(:final user) => HomeShell(
            initialMonth: widget.initialMonth,
            user: user,
            onSignOut: context.read<SessionCubit>().signOut,
          ),
        },
      ),
    );
  }
}
