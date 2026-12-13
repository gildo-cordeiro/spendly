package app.spendly.api.auth;

import app.spendly.api.error.ApiException;
import app.spendly.api.error.ErrorCode;
import app.spendly.api.user.EmailAddresses;
import app.spendly.api.user.User;
import app.spendly.api.user.UserRepository;
import java.time.Instant;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class RegistrationService {

  private static final String EMAIL_UNIQUE_INDEX = "users_email_key";

  private final UserRepository users;
  private final PasswordEncoder passwordEncoder;
  private final EmailVerificationService emailVerification;

  RegistrationService(
      UserRepository users, PasswordEncoder passwordEncoder, EmailVerificationService emailVerification) {
    this.users = users;
    this.passwordEncoder = passwordEncoder;
    this.emailVerification = emailVerification;
  }

  @Transactional
  public User register(String name, String email, String password) {
    String normalizedEmail = EmailAddresses.normalize(email);
    if (users.existsByEmail(normalizedEmail)) {
      throw new ApiException(ErrorCode.EMAIL_ALREADY_REGISTERED);
    }
    Instant now = Instant.now();
    User user;
    try {
      user = users.saveAndFlush(new User(name.strip(), normalizedEmail, passwordEncoder.encode(password), now));
    } catch (DataIntegrityViolationException e) {
      if (violates(e, EMAIL_UNIQUE_INDEX)) {
        throw new ApiException(ErrorCode.EMAIL_ALREADY_REGISTERED);
      }
      throw e;
    }
    emailVerification.issue(user, now);
    return user;
  }

  private static boolean violates(DataIntegrityViolationException e, String constraint) {
    return String.valueOf(e.getMostSpecificCause().getMessage()).contains(constraint);
  }
}
