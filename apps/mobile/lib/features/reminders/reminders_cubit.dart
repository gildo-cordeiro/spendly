import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/reminders/reminder_scheduler.dart';
import '../../core/reminders/reminder_settings.dart';
import '../../core/reminders/reminder_store.dart';

class RemindersState extends Equatable {
  const RemindersState({
    this.settings = const ReminderSettings(),
    this.loaded = false,
    this.permissionDenied = false,
    this.failed = false,
  });

  final ReminderSettings settings;
  final bool loaded;
  final bool permissionDenied;
  final bool failed;

  RemindersState copyWith({
    ReminderSettings? settings,
    bool? loaded,
    bool? permissionDenied,
    bool? failed,
  }) {
    return RemindersState(
      settings: settings ?? this.settings,
      loaded: loaded ?? this.loaded,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      failed: failed ?? this.failed,
    );
  }

  @override
  List<Object?> get props => [settings, loaded, permissionDenied, failed];
}

class RemindersCubit extends Cubit<RemindersState> {
  RemindersCubit(this._store, this._scheduler) : super(const RemindersState());

  final ReminderStore _store;
  final ReminderScheduler _scheduler;

  Future<void> load() async {
    try {
      final settings = await _store.read();
      final permitted = !settings.enabled || await _scheduler.hasPermission();
      emit(
        state.copyWith(
          settings: permitted ? settings : settings.copyWith(enabled: false),
          loaded: true,
          permissionDenied: !permitted,
        ),
      );
    } on Exception {
      emit(state.copyWith(loaded: true, failed: true));
    }
  }

  Future<void> setEnabled(bool enabled) async {
    try {
      if (enabled && !await _scheduler.requestPermission()) {
        if (!isClosed) emit(state.copyWith(permissionDenied: true));
        return;
      }
    } on Exception {
      if (!isClosed) emit(state.copyWith(failed: true));
      return;
    }
    await _apply(state.settings.copyWith(enabled: enabled));
  }

  Future<void> setTime(int hour, int minute) =>
      _apply(state.settings.copyWith(hour: hour, minute: minute));

  Future<void> setReviewTime(int hour, int minute) =>
      _apply(state.settings.copyWith(reviewHour: hour, reviewMinute: minute));

  Future<void> setFrequency(ReminderFrequency frequency) =>
      _apply(state.settings.copyWith(frequency: frequency));

  Future<void> _apply(ReminderSettings settings) async {
    try {
      await _store.write(settings);
      await _scheduler.schedule(settings);
      if (isClosed) return;
      emit(
        state.copyWith(
          settings: settings,
          permissionDenied: false,
          failed: false,
        ),
      );
    } on Exception {
      if (!isClosed) emit(state.copyWith(failed: true));
    }
  }
}
