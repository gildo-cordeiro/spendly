package app.spendly.api.auth;

record VerificationEmailRequested(String email, String name, String token) {

  @Override
  public String toString() {
    return "VerificationEmailRequested[email=" + email + "]";
  }
}
