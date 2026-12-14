import 'package:equatable/equatable.dart';

import '../../core/api/api_failure.dart';

enum SubmissionStatus { idle, submitting, failed, succeeded }

/// Estado de um envio de formulário: erro geral, erros por campo e aviso de sucesso.
final class SubmissionState extends Equatable {
  const SubmissionState({
    this.status = SubmissionStatus.idle,
    this.message,
    this.fieldErrors = const {},
  });

  const SubmissionState.submitting()
    : this(status: SubmissionStatus.submitting);

  const SubmissionState.succeeded([String? message])
    : this(status: SubmissionStatus.succeeded, message: message);

  factory SubmissionState.failedWith(
    ApiFailure failure, {
    Set<String> fields = const {},
  }) {
    if (failure is! ValidationFailure) {
      return SubmissionState(
        status: SubmissionStatus.failed,
        message: failure.message,
      );
    }
    final fieldErrors = {
      for (final MapEntry(:key, :value) in failure.fieldErrors.entries)
        if (key != null && fields.contains(key)) key: value.join(' '),
    };
    final formErrors = [
      for (final MapEntry(:key, :value) in failure.fieldErrors.entries)
        if (key == null || !fields.contains(key)) ...value,
    ];
    return SubmissionState(
      status: SubmissionStatus.failed,
      message: formErrors.isEmpty ? failure.message : formErrors.join(' '),
      fieldErrors: fieldErrors,
    );
  }

  final SubmissionStatus status;
  final String? message;
  final Map<String, String> fieldErrors;

  bool get submitting => status == SubmissionStatus.submitting;

  @override
  List<Object?> get props => [status, message, fieldErrors];
}
