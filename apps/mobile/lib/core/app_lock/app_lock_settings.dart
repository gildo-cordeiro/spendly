import 'package:equatable/equatable.dart';

class AppLockSettings extends Equatable {
  const AppLockSettings({this.enabled = false});

  /// Tempo fora do app antes de pedir a confirmação de novo.
  static const lockTimeout = Duration(minutes: 5);

  final bool enabled;

  @override
  List<Object> get props => [enabled];
}
