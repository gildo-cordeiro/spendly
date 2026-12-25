import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_lock/app_lock_settings.dart';
import '../core/app_lock/app_lock_store.dart';
import '../core/app_lock/device_authenticator.dart';
import '../core/app_lock/screen_protection.dart';
import '../core/auth/auth_repository.dart';
import '../core/couple_alerts/couple_alerts_repository.dart';
import '../core/couple_alerts/couple_alerts_service.dart';
import '../core/couple_alerts/push_messaging.dart';
import '../core/date/reference_month.dart';
import '../core/expenses/expense_repository.dart';
import '../core/notification_import/notification_import_service.dart';
import '../core/preferences/theme_mode_store.dart';
import '../core/quick_entry/quick_entry_source.dart';
import '../core/reminders/reminder_scheduler.dart';
import '../core/shared_account/shared_account_repository.dart';
import '../core/reminders/reminder_store.dart';
import '../features/expenses/expense_form_page.dart';
import '../features/expenses/expense_labels.dart' show defaultExpenseDate;
import '../features/incomes/income_form_page.dart';
import '../features/app_lock/app_lock_cubit.dart';
import '../features/app_lock/app_lock_gate.dart';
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
    this.quickEntry,
    this.pushMessaging = const UnavailablePushMessaging(),
    this.initialThemeMode = ThemeMode.system,
    this.appLockStore,
    this.deviceAuthenticator = const UnavailableDeviceAuthenticator(),
    this.screenProtection = const NoScreenProtection(),
    this.initialAppLock = const AppLockSettings(),
    super.key,
  });

  final ReferenceMonth initialMonth;
  final AuthRepository authRepository;
  final ThemeModeStore themeModeStore;
  final ReminderStore reminderStore;
  final ReminderScheduler reminderScheduler;
  final NotificationImportService? notificationImport;
  final QuickEntrySource? quickEntry;
  final PushMessaging pushMessaging;
  final ThemeMode initialThemeMode;
  final AppLockStore? appLockStore;
  final DeviceAuthenticator deviceAuthenticator;
  final ScreenProtection screenProtection;
  final AppLockSettings initialAppLock;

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
          BlocProvider(
            create: (_) => AppLockCubit(
              store: appLockStore ?? MemoryAppLockStore(),
              authenticator: deviceAuthenticator,
              screenProtection: screenProtection,
              initial: initialAppLock,
            ),
          ),
        ],
        child: _SpendlyView(
          initialMonth: initialMonth,
          reminderScheduler: reminderScheduler,
          notificationImport: notificationImport,
          quickEntry: quickEntry,
          pushMessaging: pushMessaging,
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
    required this.quickEntry,
    required this.pushMessaging,
  });

  final ReferenceMonth initialMonth;
  final ReminderScheduler reminderScheduler;
  final NotificationImportService? notificationImport;
  final QuickEntrySource? quickEntry;
  final PushMessaging pushMessaging;

  @override
  State<_SpendlyView> createState() => _SpendlyViewState();
}

class _SpendlyViewState extends State<_SpendlyView> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<void>? _reminderTaps;
  StreamSubscription<void>? _reviewTaps;
  StreamSubscription<void>? _coupleTaps;
  final _coupleOpens = StreamController<void>.broadcast();
  var _coupleTapPending = false;
  var _coupleOpenWanted = false;
  var _reviewTapPending = false;
  StreamSubscription<void>? _quickEntryOpens;
  QuickEntryKind? _quickEntryPending;
  var _wasSignedIn = false;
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
    _coupleTaps = widget.pushMessaging.taps.listen((_) => _openCouple());
    _quickEntryOpens = widget.quickEntry?.opens.listen(
      (_) => unawaited(_receiveQuickEntry()),
    );
    unawaited(_receiveQuickEntry());
    unawaited(_checkLaunchedByReminder());
    unawaited(_checkLaunchedByPush());
  }

  @override
  void dispose() {
    unawaited(_reminderTaps?.cancel());
    unawaited(_reviewTaps?.cancel());
    unawaited(_coupleTaps?.cancel());
    unawaited(_quickEntryOpens?.cancel());
    unawaited(_coupleOpens.close());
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

  Future<void> _checkLaunchedByPush() async {
    try {
      if (await widget.pushMessaging.launchedByPush()) _openCouple();
    } on Exception {
      return;
    }
  }

  Future<void> _receiveQuickEntry() async {
    final kind = await widget.quickEntry?.consume();
    if (kind == null || !mounted) return;
    _quickEntryPending = kind;
    _openQuickEntry();
  }

  void _openQuickEntry() {
    final kind = _quickEntryPending;
    if (kind == null || !mounted) return;
    if (context.read<SessionCubit>().state is! SignedIn) return;
    final navigator = _navigatorKey.currentState;
    final navigatorContext = _navigatorKey.currentContext;
    if (navigator == null || navigatorContext == null) return;
    _quickEntryPending = null;
    final now = DateTime.now();
    final date = defaultExpenseDate(ReferenceMonth.fromDate(now), now);
    unawaited(switch (kind) {
      QuickEntryKind.expense => ExpenseFormPage.open(
        navigatorContext,
        initialDate: date,
      ),
      QuickEntryKind.income => IncomeFormPage.open(
        navigatorContext,
        initialDate: date,
      ),
    });
  }

  void _openCouple() {
    if (!mounted) return;
    if (context.read<SessionCubit>().state is! SignedIn) {
      _coupleTapPending = true;
      return;
    }
    _coupleTapPending = false;
    _coupleOpenWanted = true;
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _coupleOpens.add(null);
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

  void _signOut(BuildContext context) {
    final alerts = context.read<CoupleAlertsService>();
    final session = context.read<SessionCubit>();
    unawaited(
      alerts
          .disconnect()
          .timeout(const Duration(seconds: 3), onTimeout: () {})
          .then((_) => session.signOut()),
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
          if (state is SignedIn && _coupleTapPending) {
            _openCouple();
          }
          if (state is SignedIn && _reminderTapPending) {
            _openExpenseFromReminder();
          }
          if (state is SignedIn && _reviewTapPending) {
            _openReview();
          }
          if (state is SignedOut && _wasSignedIn) _quickEntryPending = null;
          _wasSignedIn = state is SignedIn;
          if (state is SignedIn) _openQuickEntry();
        },
        child: AppLockGate(
          onSignOut: () => _signOut(context),
          child: child ?? const SizedBox.shrink(),
        ),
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
            child: _CoupleOpenListener(
              opens: _coupleOpens.stream,
              consumeWanted: () {
                final wanted = _coupleOpenWanted;
                _coupleOpenWanted = false;
                return wanted;
              },
              child: HomeShell(
                initialMonth: widget.initialMonth,
                user: user,
                onSignOut: () => _signOut(context),
                notificationImport: widget.notificationImport,
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _CoupleOpenListener extends StatefulWidget {
  const _CoupleOpenListener({
    required this.opens,
    required this.consumeWanted,
    required this.child,
  });

  final Stream<void> opens;
  final bool Function() consumeWanted;
  final Widget child;

  @override
  State<_CoupleOpenListener> createState() => _CoupleOpenListenerState();
}

class _CoupleOpenListenerState extends State<_CoupleOpenListener> {
  StreamSubscription<void>? _subscription;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>();
    void open() {
      if (widget.consumeWanted()) unawaited(profile.load(selectCouple: true));
    }

    _subscription = widget.opens.listen((_) => open());
    open();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
