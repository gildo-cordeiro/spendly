import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spendly_api/spendly_api.dart';

import '../../core/date/reference_month.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../../features/account/my_data_page.dart';
import '../../features/auth/account_button.dart';
import '../../features/auth/email_verification_banner.dart';
import '../../features/cards/cards_page.dart';
import '../../features/categories/categories_page.dart';
import '../../features/goals/goals_page.dart';
import '../../features/installments/installment_schedule_page.dart';
import '../../features/monthly_sheet/monthly_sheet_page.dart';
import '../../features/notifications/notifications_bell.dart';
import '../../features/planning/planning_page.dart';
import '../../features/shared_account/accept_invitation_page.dart';
import '../../features/shared_account/invite_page.dart';
import '../../features/shared_account/no_couple_view.dart';
import '../../features/shared_account/profile_cubit.dart';
import '../../features/shared_account/profile_selector.dart';
import '../../features/settings/settings_page.dart';
import '../../features/settlement/settlement_page.dart';
import '../../features/shared_account/shared_account_page.dart';
import '../../features/summary/summary_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../../features/app_lock/app_lock_cubit.dart';
import '../../features/app_lock/app_lock_invitation.dart';
import '../ui/ui.dart';

enum HomeDestination {
  tasks(
    'Tarefas',
    'Lista de tarefas',
    Icons.checklist_outlined,
    Icons.checklist,
    usesMonth: false,
  ),
  summary(
    'Resumo',
    'Resumo financeiro',
    Icons.insights_outlined,
    Icons.insights,
  ),
  monthlySheet(
    'Planilha',
    'Planilha mensal',
    Icons.table_chart_outlined,
    Icons.table_chart,
  ),
  planning(
    'Planejamento',
    'Planejamento do mês',
    Icons.flag_outlined,
    Icons.flag,
  );

  const HomeDestination(
    this.label,
    this.title,
    this.icon,
    this.selectedIcon, {
    this.usesMonth = true,
  });

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final bool usesMonth;
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.initialMonth,
    required this.user,
    required this.onSignOut,
    this.notificationImport,
    super.key,
  });

  final ReferenceMonth initialMonth;
  final User user;
  final VoidCallback onSignOut;
  final NotificationImportService? notificationImport;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  var _destination = HomeDestination.summary;
  late var _month = widget.initialMonth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.notificationImport?.start());
    WidgetsBinding.instance.addPostFrameCallback((_) => _inviteToLock());
  }

  Future<void> _inviteToLock() async {
    final lock = context.read<AppLockCubit>();
    if (!await lock.shouldInvite() || !mounted) return;
    final accepted = await AppLockInvitation.show(context);
    if (accepted == true) await lock.enable();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.notificationImport?.start());
    }
  }

  Future<void> _invite() async {
    final profile = context.read<ProfileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final sent = await InvitePage.open(context);
    if (sent == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Convite enviado.')));
      await profile.load(selectCouple: true);
    }
  }

  Future<void> _acceptInvitation() async {
    final profile = context.read<ProfileCubit>();
    final accepted = await AcceptInvitationPage.open(context);
    if (accepted == true) {
      await profile.load(selectCouple: true);
    }
  }

  Future<void> _openSharedAccount() async {
    final profile = context.read<ProfileCubit>();
    if (profile.state.account == null) {
      profile.select(couple: true);
      return;
    }
    final left = await SharedAccountPage.open(context);
    if (left == true) {
      await profile.load(selectCouple: false);
    } else {
      await profile.load();
    }
  }

  String get _firstName => widget.user.name.trim().split(RegExp(r'\s+')).first;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final profile = context.watch<ProfileCubit>().state;
    final showNoCouple =
        profile.loaded && profile.coupleSelected && profile.account == null;
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          current.message != null && current.message != previous.message,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message!))),
      child: Scaffold(
        appBar: AppBar(
          leading: AccountButton(
            user: user,
            onSignOut: widget.onSignOut,
            onOpenCategories: () => CategoriesPage.open(context, month: _month),
            onOpenCards: () => CardsPage.open(context),
            onOpenInstallments: () => InstallmentSchedulePage.open(context),
            onOpenGoals: () => GoalsPage.open(context),
            onOpenAccount: () => MyDataPage.open(context),
            onOpenSettings: () => SettingsPage.open(
              context,
              onOpenSharedAccount: () {
                if (context.read<ProfileCubit>().state.account == null) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
                _openSharedAccount();
              },
              onOpenSettlement: profile.coupleActive
                  ? () => SettlementPage.open(context, month: _month)
                  : null,
              notificationImport: widget.notificationImport,
              salaryDays: profile.coupleActive,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_destination.label),
              if (_firstName.isNotEmpty)
                Text(
                  'Olá, $_firstName',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.textSecondary),
                ),
            ],
          ),
          actions: [
            NotificationsBell(service: widget.notificationImport),
            const SizedBox(width: SpendlySpacing.xs),
          ],
        ),
        body: Column(
          children: [
            if (!user.emailVerified) EmailVerificationBanner(email: user.email),
            if (_destination.usesMonth)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SpendlySpacing.lg,
                  SpendlySpacing.xs,
                  SpendlySpacing.lg,
                  0,
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: BorderSide(color: context.palette.border),
                    ),
                  ),
                  child: MonthPicker(
                    value: _month,
                    compact: true,
                    expand: true,
                    onChanged: (month) => setState(() => _month = month),
                  ),
                ),
              ),
            const ProfileSelector(),
            Expanded(
              child: Stack(
                children: [
                  Offstage(
                    offstage: showNoCouple,
                    child: KeyedSubtree(
                      key: ValueKey(profile.coupleActive),
                      child: _FadeIndexedStack(
                        index: _destination.index,
                        children: [
                          const TasksPage(),
                          SummaryPage(month: _month),
                          MonthlySheetPage(month: _month),
                          PlanningPage(
                            key: ValueKey(_month),
                            month: _month,
                            embedded: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showNoCouple)
                    NoCoupleView(
                      onInvite: _invite,
                      onHaveInvitation: _acceptInvitation,
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: NavigationBar(
            selectedIndex: _destination.index,
            onDestinationSelected: (index) =>
                setState(() => _destination = HomeDestination.values[index]),
            destinations: [
              for (final destination in HomeDestination.values)
                NavigationDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: destination.label,
                  tooltip: destination.title,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [IndexedStack] que mantém o estado das abas e faz a aba nova surgir com
/// um leve fade e deslize.
class _FadeIndexedStack extends StatefulWidget {
  const _FadeIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<_FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SpendlyMotion.medium,
    value: 1,
  );
  late final _curved = CurvedAnimation(
    parent: _controller,
    curve: SpendlyMotion.curve,
  );
  late final _offset = Tween(
    begin: const Offset(0, 0.015),
    end: Offset.zero,
  ).animate(_curved);

  @override
  void didUpdateWidget(_FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(
        position: _offset,
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}
