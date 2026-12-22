import 'package:equatable/equatable.dart';

enum ReminderFrequency {
  daily('Todos os dias'),
  weekdays('Dias úteis'),
  weekly('Uma vez por semana');

  const ReminderFrequency(this.label);

  final String label;
}

class ReminderSettings extends Equatable {
  const ReminderSettings({
    this.enabled = false,
    this.hour = 20,
    this.minute = 0,
    this.frequency = ReminderFrequency.daily,
    this.reviewHour = 20,
    this.reviewMinute = 0,
  });

  final bool enabled;
  final int hour;
  final int minute;
  final ReminderFrequency frequency;
  final int reviewHour;
  final int reviewMinute;

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get reviewTimeLabel =>
      '${reviewHour.toString().padLeft(2, '0')}:'
      '${reviewMinute.toString().padLeft(2, '0')}';

  ReminderSettings copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    ReminderFrequency? frequency,
    int? reviewHour,
    int? reviewMinute,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      frequency: frequency ?? this.frequency,
      reviewHour: reviewHour ?? this.reviewHour,
      reviewMinute: reviewMinute ?? this.reviewMinute,
    );
  }

  @override
  List<Object?> get props => [
    enabled,
    hour,
    minute,
    frequency,
    reviewHour,
    reviewMinute,
  ];
}
