import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/spendly_theme.dart';
import 'package:spendly/core/reminders/reminder_scheduler.dart';
import 'package:spendly/core/reminders/reminder_settings.dart';
import 'package:spendly/core/reminders/reminder_store.dart';
import 'package:spendly/features/reminders/reminders_page.dart';

import '../../support/fake_api.dart';

void main() {
  late MemoryReminderStore store;
  late FakeReminderScheduler scheduler;

  setUp(() {
    store = MemoryReminderStore();
    scheduler = FakeReminderScheduler();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ReminderStore>.value(value: store),
          RepositoryProvider<ReminderScheduler>.value(value: scheduler),
        ],
        child: MaterialApp(
          theme: SpendlyTheme.light(),
          home: const RemindersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ativar mostra horário e frequência e agenda o lembrete', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('Horário'), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Horário'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('Dias úteis'), findsOneWidget);
    expect(scheduler.scheduled.single.enabled, isTrue);

    await tester.tap(find.text('Dias úteis'));
    await tester.pumpAndSettle();

    expect(store.settings.frequency, ReminderFrequency.weekdays);
  });

  testWidgets('sem permissão mostra o aviso e deixa desligado', (tester) async {
    scheduler.permitted = false;
    await pumpPage(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.textContaining('permissão de notificações'), findsOneWidget);
    expect(find.text('Horário'), findsNothing);
    expect(store.settings.enabled, isFalse);
  });
}
