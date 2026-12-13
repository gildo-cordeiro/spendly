package app.spendly.api.user;

import java.util.Locale;

public final class EmailAddresses {

  private EmailAddresses() {}

  public static String normalize(String email) {
    return email.strip().toLowerCase(Locale.ROOT);
  }
}
