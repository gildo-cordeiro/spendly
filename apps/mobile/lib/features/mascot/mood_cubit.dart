import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

final class MoodState extends Equatable {
  const MoodState({
    this.mood,
    this.mascot,
    this.couple = false,
    this.loaded = false,
  });

  final Mood? mood;
  final MascotPreference? mascot;
  final bool couple;
  final bool loaded;

  @override
  List<Object?> get props => [mood, mascot, couple, loaded];
}

class MoodCubit extends Cubit<MoodState> with SafeEmit<MoodState> {
  MoodCubit(this._repository, this.month) : super(const MoodState()) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  final ReferenceMonth month;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final couple = _repository.profile == 'COUPLE';
    try {
      final results = await Future.wait<Object?>([
        _repository.mood(month),
        if (!couple) _repository.mascot().catchError((_) => null),
      ]);
      if (request == _request) {
        safeEmit(
          MoodState(
            mood: results[0] as Mood,
            mascot: couple ? null : results[1] as MascotPreference?,
            couple: couple,
            loaded: true,
          ),
        );
      }
    } on ApiFailure {
      if (request == _request) safeEmit(const MoodState(loaded: true));
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
