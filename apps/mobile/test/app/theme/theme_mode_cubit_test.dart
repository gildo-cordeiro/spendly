import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly/app/theme/theme_mode_cubit.dart';

import '../../support/fake_api.dart';

void main() {
  late MemoryThemeModeStore store;

  setUp(() => store = MemoryThemeModeStore());

  blocTest<ThemeModeCubit, ThemeMode>(
    'guarda a aparência escolhida',
    build: () => ThemeModeCubit(store),
    act: (cubit) => cubit.select(ThemeMode.dark),
    expect: () => [ThemeMode.dark],
    verify: (_) => expect(store.mode, ThemeMode.dark),
  );

  blocTest<ThemeModeCubit, ThemeMode>(
    'escolher a mesma aparência não regrava',
    build: () => ThemeModeCubit(store, ThemeMode.light),
    act: (cubit) => cubit.select(ThemeMode.light),
    expect: () => <ThemeMode>[],
    verify: (_) => expect(store.mode, isNull),
  );
}
