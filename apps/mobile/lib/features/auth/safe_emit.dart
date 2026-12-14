import 'package:flutter_bloc/flutter_bloc.dart';

/// Um envio pode terminar depois que a tela fechou (voltar, logout); aí o resultado é ignorado.
mixin SafeEmit<S> on Cubit<S> {
  void safeEmit(S state) {
    if (!isClosed) {
      emit(state);
    }
  }
}
