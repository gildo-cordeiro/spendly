/// Validação só de formato; as regras de conta ficam na API.
abstract final class AuthValidators {
  static final _emailFormat = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Informe seu nome.' : null;

  static String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) {
      return 'Informe seu e-mail.';
    }
    return _emailFormat.hasMatch(email) ? null : 'Informe um e-mail válido.';
  }

  static String? currentPassword(String? value) =>
      (value ?? '').isEmpty ? 'Informe sua senha.' : null;

  static String? resetLinkOrCode(String? value) =>
      (value ?? '').trim().isEmpty ? 'Cole o link ou código do e-mail.' : null;

  static String? newPassword(String? value) {
    final length = (value ?? '').length;
    if (length < 8) {
      return 'A senha precisa ter pelo menos 8 caracteres.';
    }
    return length > 72 ? 'A senha pode ter no máximo 72 caracteres.' : null;
  }
}
