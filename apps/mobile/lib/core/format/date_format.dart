import 'package:spendly_api/spendly_api.dart';

String formatDate(Date date) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';
}
