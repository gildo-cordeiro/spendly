import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendly/core/reminders/reminder_settings.dart';
import 'package:spendly/features/reminders/reminders_cubit.dart';

import '../../support/fake_api.dart';

void main() {
  late MemoryReminderStore store;
  late FakeReminderScheduler scheduler;

  setUp(() {
    store = MemoryReminderStore();
    scheduler = FakeReminderScheduler();
  });

  RemindersCubit build() => RemindersCubit(store, scheduler);

  test('começa desligado às 20:00, todos os dias', () async {
    final cubit = build();
    await cubit.load();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.settings, const ReminderSettings());
    expect(cubit.state.settings.timeLabel, '20:00');
  });

  test('ativar pede permissão, guarda e agenda', () async {
    final cubit = build();
    await cubit.load();
    await cubit.setEnabled(true);

    expect(cubit.state.settings.enabled, isTrue);
    expect(store.settings.enabled, isTrue);
    expect(scheduler.scheduled.single.enabled, isTrue);
  });

  test('muda o horário do aviso de revisão e guarda', () async {
    final cubit = build();
    await cubit.load();
    await cubit.setReviewTime(21, 30);

    expect(cubit.state.settings.reviewTimeLabel, '21:30');
    expect(store.settings.reviewHour, 21);
    expect(scheduler.scheduled.single.reviewMinute, 30);
  });

  test('sem permissão não ativa nem agenda', () async {
    scheduler.permitted = false;
    final cubit = build();
    await cubit.load();
    await cubit.setEnabled(true);

    expect(cubit.state.settings.enabled, isFalse);
    expect(cubit.state.permissionDenied, isTrue);
    expect(store.settings.enabled, isFalse);
    expect(scheduler.scheduled, isEmpty);
  });

  test('muda horário e frequência e reagenda', () async {
    final cubit = build();
    await cubit.load();
    await cubit.setEnabled(true);
    await cubit.setTime(7, 5);
    await cubit.setFrequency(ReminderFrequency.weekdays);

    expect(store.settings.timeLabel, '07:05');
    expect(store.settings.frequency, ReminderFrequency.weekdays);
    expect(scheduler.scheduled.last, store.settings);
  });

  test('desativar cancela o agendamento', () async {
    store.settings = const ReminderSettings(enabled: true);
    final cubit = build();
    await cubit.load();
    await cubit.setEnabled(false);

    expect(scheduler.scheduled.last.enabled, isFalse);
  });

  test('permissão revogada no sistema desliga o lembrete ao abrir', () async {
    store.settings = const ReminderSettings(enabled: true);
    scheduler.permitted = false;
    final cubit = build();
    await cubit.load();

    expect(cubit.state.settings.enabled, isFalse);
    expect(cubit.state.permissionDenied, isTrue);
  });

  blocTest<RemindersCubit, RemindersState>(
    'falha ao guardar vira aviso',
    build: () => RemindersCubit(_FailingStore(), scheduler),
    act: (cubit) => cubit.setTime(8, 0),
    expect: () => [
      isA<RemindersState>().having((s) => s.failed, 'failed', true),
    ],
  );
}

class _FailingStore extends MemoryReminderStore {
  @override
  Future<void> write(ReminderSettings settings) async =>
      throw Exception('sem espaço');
}
