import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/date/reference_month.dart';

void main() {
  runApp(SpendlyApp(initialMonth: ReferenceMonth.fromDate(DateTime.now())));
}
