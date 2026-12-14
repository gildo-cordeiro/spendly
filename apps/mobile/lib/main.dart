import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/api/api_client.dart';
import 'core/auth/auth_repository.dart';
import 'core/auth/refresh_token_store.dart';
import 'core/date/reference_month.dart';

void main() {
  runApp(
    SpendlyApp(
      initialMonth: ReferenceMonth.fromDate(DateTime.now()),
      authRepository: AuthRepository(
        apiClient: ApiClient(),
        tokenStore: const SecureRefreshTokenStore(),
      ),
    ),
  );
}
