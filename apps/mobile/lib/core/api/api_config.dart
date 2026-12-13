/// URL base da API, definida no build com `--dart-define=API_BASE_URL=...`.
///
/// O padrão aponta para a API local vista do emulador Android.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
