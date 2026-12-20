/// Aceita o link inteiro do e-mail ou só o código, já que o app não abre o link sozinho.
String extractResetToken(String input) {
  final text = input.trim();
  final uri = Uri.tryParse(text);
  final fromQuery = uri?.queryParameters['token'];
  return fromQuery == null || fromQuery.isEmpty ? text : fromQuery;
}
