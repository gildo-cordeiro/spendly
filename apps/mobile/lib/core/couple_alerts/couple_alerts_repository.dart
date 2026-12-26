import 'package:spendly_api/spendly_api.dart';

import '../auth/auth_repository.dart';
import 'couple_alert_preferences.dart';

class CoupleAlertsRepository {
  CoupleAlertsRepository(this._auth);

  final AuthRepository _auth;

  Future<CoupleAlertPreferences> load() async {
    final alerts = await _auth.authorized(
      (api, headers) => api.getAccountApi().getCoupleAlerts(headers: headers),
    );
    return _preferences(alerts);
  }

  Future<CoupleAlertPreferences> save(
    CoupleAlertPreferences preferences,
  ) async {
    final alerts = await _auth.authorized(
      (api, headers) => api.getAccountApi().updateCoupleAlerts(
        coupleAlertsRequest: CoupleAlertsRequest(
          (b) => b
            ..enabled = preferences.enabled
            ..expenses = preferences.expenses
            ..incomes = preferences.incomes
            ..invoices = preferences.invoices
            ..showAmount = preferences.showAmount
            ..categoryLimits = preferences.categoryLimits
            ..reserveYield = preferences.reserveYield,
        ),
        headers: headers,
      ),
    );
    return _preferences(alerts);
  }

  Future<void> registerDevice(String token) => _auth.authorized(
    (api, headers) => api.getAccountApi().registerDevice(
      deviceTokenRequest: DeviceTokenRequest((b) => b.token = token),
      headers: headers,
    ),
  );

  Future<void> unregisterDevice(String token) => _auth.authorized(
    (api, headers) => api.getAccountApi().unregisterDevice(
      deviceTokenRequest: DeviceTokenRequest((b) => b.token = token),
      headers: headers,
    ),
  );

  CoupleAlertPreferences _preferences(CoupleAlerts alerts) =>
      CoupleAlertPreferences(
        enabled: alerts.enabled,
        expenses: alerts.expenses,
        incomes: alerts.incomes,
        invoices: alerts.invoices,
        showAmount: alerts.showAmount,
        categoryLimits: alerts.categoryLimits,
        reserveYield: alerts.reserveYield,
      );
}
