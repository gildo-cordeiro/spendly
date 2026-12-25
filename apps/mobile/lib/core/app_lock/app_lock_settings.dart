import 'package:equatable/equatable.dart';

class AppLockSettings extends Equatable {
  const AppLockSettings({this.enabled = false, this.timeout = defaultTimeout});

  static const defaultTimeout = Duration(minutes: 1);

  static const timeoutOptions = [
    (Duration.zero, 'Imediato'),
    (Duration(minutes: 1), '1 minuto'),
    (Duration(minutes: 5), '5 minutos'),
    (Duration(minutes: 15), '15 minutos'),
  ];

  final bool enabled;
  final Duration timeout;

  AppLockSettings copyWith({bool? enabled, Duration? timeout}) =>
      AppLockSettings(
        enabled: enabled ?? this.enabled,
        timeout: timeout ?? this.timeout,
      );

  @override
  List<Object> get props => [enabled, timeout];
}
