import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/auth_repository.dart';
import '../core/couple_alerts/couple_alerts_repository.dart';
import '../core/couple_alerts/couple_alerts_service.dart';
import '../core/couple_alerts/push_messaging.dart';
import '../core/date/reference_month.dart';
import '../core/expenses/expense_repository.dart';
import '../core/notification_import/notification_import_service.dart';
import '../core/preferences/theme_mode_store.dart';
import '../core/reminders/reminder_scheduler.dart';
import '../core/shared_account/shared_account_repository.dart';
import '../core/reminders/reminder_store.dart';
import '../features/expenses/expense_form_page.dart';
import '../features/expenses/expense_labels.dart' show defaultExpenseDate;
import '../features/auth/login_page.dart';
import '../features/notification_import/notification_import_page.dart';
import '../features/auth/session_cubit.dart';
import '../features/auth/session_views.dart';
import '../features/shared_account/profile_cubit.dart';
import 'home/home_shell.dart';
import 'theme/spendly_theme.dart';
import 'theme/theme_mode_cubit.dart';

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({
    required this.initialMonth,
    required this.authRepository,
    required this.themeModeStore,
    required this.reminderStore,
    required this.reminderScheduler,
    this.notificationImport,
    this.pushMessaging = const UnavailablePushMessaging(),
    this.initialThemeMode = ThemeMode.system,
    super.key,
  });

  final ReferenceMonth initialMonth;
  final AuthRepository authRepository;
  final ThemeModeStore themeModeStore;
  final ReminderStore reminderStore;
  final ReminderScheduler reminderScheduler;
  final NotificationImportService? notificationImport;
  final PushMessaging pushMessaging;
  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: reminderStore),
        RepositoryProvider.value(value: reminderScheduler),
        RepositoryProvider(
          create: (_) => SharedAccountRepository(authRepository),
        ),
        RepositoryProvider(
          create: (_) => CoupleAlertsRepository(authRepository),
        ),
        RepositoryProvider(
          create: (context) => CoupleAlertsService(
            context.read<CoupleAlertsRepository>(),
            pushMessaging,
          ),
        ),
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
        child: _SpendlyView(
          initialMonth: initialMonth,
          reminderScheduler: reminderScheduler,
          notificationImport: notificationImport,
        ),
      ),
    );
  }
}

class _SpendlyView extends StatefulWidget {
  const _SpendlyView({
    required this.initialMonth,
    required this.reminderScheduler,
    required this.notificationImport,
  });

  final ReferenceMonth initialMonth;
  final ReminderScheduler reminderScheduler;
  final NotificationImportService? notificationImport;

  @override
  State<_SpendlyView> createState() => _SpendlyViewState();
}

class _SpendlyViewState extends State<_SpendlyView> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<void>? _reminderTaps;
  StreamSubscription<void>? _reviewTaps;
  var _reviewTapPending = false;
  var _reminderTapPending = false;

  @override
  void initState() {
    super.initState();
    _reminderTaps = widget.reminderScheduler.taps.listen(
      (_) => _openExpenseFromReminder(),
    );
    _reviewTaps = widget.reminderScheduler.reviewTaps.listen(
      (_) => _openReview(),
    );
    unawaited(_checkLaunchedByReminder());
  }

  @override
  void dispose() {
    unawaited(_reminderTaps?.cancel());
    unawaited(_reviewTaps?.cancel());
    super.dispose();
  }

  Future<void> _checkLaunchedByReminder() async {
    try {
      if (await widget.reminderScheduler.launchedByReminder()) {
        _openExpenseFromReminder();
      } else if (await widget.reminderScheduler.launchedByReview()) {
        _openReview();
      }
    } on Exception {
      return;
    }
  }

  void _openReview() {
    final service = widget.notificationImport;
    if (!mounted || service == null) return;
    if (context.read<SessionCubit>().state is! SignedIn) {
      _reviewTapPending = true;
      return;
    }
    _reviewTapPending = false;
    final navigatorContext = _navigatorKey.currentContext;
    if (navigatorContext == null) return;
    unawaited(NotificationImportPage.open(navigatorContext, service));
  }

  void _openExpenseFromReminder() {
    if (!mounted) return;
    if (context.read<SessionCubit>().state is! SignedIn) {
      _reminderTapPending = true;
      return;
    }
    _reminderTapPending = false;
    final navigator = _navigatorKey.currentState;
    final navigatorContext = _navigatorKey.currentContext;
    if (navigator == null || navigatorContext == null) return;
    final now = DateTime.now();
    unawaited(
      ExpenseFormPage.open(
        navigatorContext,
        initialDate: defaultExpenseDate(ReferenceMonth.fromDate(now), now),
      ),
    );
  }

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
        listener: (_, state) {
          _navigatorKey.currentState?.popUntil((route) => route.isFirst);
          if (state is SignedIn) {
            unawaited(context.read<CoupleAlertsService>().sync());
          }
          if (state is SignedIn && _reminderTapPending) {
            _openExpenseFromReminder();
          }
          if (state is SignedIn && _reviewTapPending) {
            _openReview();
          }
        },
        child: child,
      ),
      home: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, state) => switch (state) {
          SessionRestoring() => const SessionRestoringView(),
          SessionUnavailable(:final message) => SessionUnavailableView(
            message: message,
          ),
          SignedOut() => const LoginPage(),
          SignedIn(:final user) => BlocProvider(
            create: (context) => ProfileCubit(
              context.read<SharedAccountRepository>(),
              context.read<ExpenseRepository>(),
            )..load(),
            child: HomeShell(
              initialMonth: widget.initialMonth,
              user: user,
              onSignOut: () {
                final alerts = context.read<CoupleAlertsService>();
                final session = context.read<SessionCubit>();
                unawaited(alerts.disconnect().then((_) => session.signOut()));
              },
              notificationImport: widget.notificationImport,
            ),
          ),
        },
      ),
    );
  }
}
