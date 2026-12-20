import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/preferences/theme_mode_store.dart';

/// Aparência escolhida pelo usuário: automática (segue o sistema), clara ou
/// escura. Fica guardada no aparelho.
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit(this._store, [super.initialState = ThemeMode.system]);

  final ThemeModeStore _store;

  Future<void> select(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    try {
      await _store.write(mode);
    } on Exception {
      return;
    }
  }
}
