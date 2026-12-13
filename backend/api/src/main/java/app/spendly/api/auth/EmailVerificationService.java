package app.spendly.api.auth;

import app.spendly.api.error.ApiException;
import app.spendly.api.error.ErrorCode;
import app.spendly.api.user.EmailAddresses;
import app.spendly.api.user.User;
import app.spendly.api.user.UserRepository;
import java.time.Instant;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EmailVerificationService {

  private final EmailVerificationTokenRepository tokens;
  private final UserRepository users;
  private final AuthProperties properties;
  private final ApplicationEventPublisher events;

  EmailVerificationService(
      EmailVerificationTokenRepository tokens,
      UserRepository users,
      AuthProperties properties,
      ApplicationEventPublisher events) {
    this.tokens = tokens;
    this.users = users;
    this.properties = properties;
    this.events = events;
  }

  @Transactional
  void issue(User user, Instant now) {
    tokens.deleteUnusedByUserId(user.getId());
    String token = OpaqueTokens.generate();
    tokens.save(new EmailVerificationToken(
        user.getId(), OpaqueTokens.hash(token), now, now.plus(properties.emailVerificationTtl())));
    events.publishEvent(new VerificationEmailRequested(user.getEmail(), user.getName(), token));
  }

  @Transactional
  public void confirm(String token) {
    Instant now = Instant.now();
    String tokenHash = OpaqueTokens.hash(token);
    if (tokens.consume(tokenHash, now) == 0) {
      throw new ApiException(ErrorCode.INVALID_VERIFICATION_TOKEN);
    }
    EmailVerificationToken consumed = tokens.findByTokenHash(tokenHash).orElseThrow();
    users.findById(consumed.getUserId()).orElseThrow().markEmailVerified(now);
  }

  /** Não revela se o e-mail tem conta: quem chama responde igual em todos os casos. */
  @Transactional
  public void resend(String email) {
    Instant now = Instant.now();
    users.findByEmail(EmailAddresses.normalize(email))
        .filter(user -> !user.isEmailVerified())
        .filter(user -> outsideCooldown(user, now))
        .ifPresent(user -> issue(user, now));
  }

  private boolean outsideCooldown(User user, Instant now) {
    return tokens.findFirstByUserIdOrderByCreatedAtDesc(user.getId())
        .map(last -> !last.getCreatedAt().plus(properties.emailVerificationResendCooldown()).isAfter(now))
        .orElse(true);
  }
}
