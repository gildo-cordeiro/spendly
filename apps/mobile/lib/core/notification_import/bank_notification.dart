import 'package:equatable/equatable.dart';

class BankNotification extends Equatable {
  const BankNotification({
    required this.packageName,
    required this.title,
    required this.text,
    required this.postedAt,
  });

  final String packageName;
  final String title;
  final String text;
  final DateTime postedAt;

  @override
  List<Object?> get props => [packageName, title, text, postedAt];
}
