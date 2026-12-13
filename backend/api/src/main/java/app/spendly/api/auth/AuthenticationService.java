package app.spendly.api.auth;

import app.spendly.api.auth.AccessTokenIssuer.IssuedAccessToken;
import app.spendly.api.error.ApiException;
import app.spendly.api.error.ErrorCode;
import app.spendly.api.user.EmailAddresses;
import app.spendly.api.user.User;
import app.spendly.api.user.UserRepository;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Login com e-mail ainda não verificado é aceito de propósito enquanto não há envio real de
 * e-mail (ADR 0009); a resposta informa {@code emailVerified} para os apps.
 */
@Service
public class AuthenticationService {

  private final UserRepository users;
  private final AuthSessionRepository sessions;
  private final RefreshTokenRepository refreshTokens;
  private final PasswordEncoder passwordEncoder;
  private final AccessTokenIssuer accessTokens;
  private final TokenProperties properties;
  private final String dummyPasswordHash;

  AuthenticationService(
      UserRepository users,
      AuthSessionRepository sessions,
      RefreshTokenRepository refreshTokens,
      PasswordEncoder passwordEncoder,
      AccessTokenIssuer accessTokens,
      TokenProperties properties) {
    this.users = users;
    this.sessions = sessions;
    this.refreshTokens = refreshTokens;
    this.passwordEncoder = passwordEncoder;
    this.accessTokens = accessTokens;
    this.properties = properties;
    this.dummyPasswordHash = passwordEncoder.encode(OpaqueTokens.generate());
  }

  @Transactional
  public AuthResult login(String email, String password, String deviceName) {
    Optional<User> user = users.findByEmail(EmailAddresses.normalize(email));
    boolean passwordMatches = passwordFits(password)
        && passwordEncoder.matches(password, user.map(User::getPasswordHash).orElse(dummyPasswordHash));
    if (user.isEmpty() || !passwordMatches) {
      throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
    }
    Instant now = Instant.now();
    AuthSession session = sessions.save(new AuthSession(user.get().getId(), blankToNull(deviceName), now));
    return issueTokens(user.get(), session, now);
  }

  /** O reuso de um refresh já trocado indica roubo: a sessão inteira do dispositivo é revogada. */
  @Transactional(noRollbackFor = ApiException.class)
  public AuthResult refresh(String rawToken) {
    String tokenHash = OpaqueTokens.hash(rawToken);
    UUID sessionId = refreshTokens.findSessionIdByTokenHash(tokenHash).orElseThrow(AuthenticationService::invalidRefresh);
    AuthSession session = sessions.findByIdForUpdate(sessionId).orElseThrow(AuthenticationService::invalidRefresh);
    RefreshToken token = refreshTokens.findByTokenHash(tokenHash).orElseThrow(AuthenticationService::invalidRefresh);
    Instant now = Instant.now();
    if (session.isRevoked() || token.isExpired(now)) {
      throw invalidRefresh();
    }
    if (token.isUsed()) {
      session.revoke(now);
      throw invalidRefresh();
    }
    token.markUsed(now);
    session.touch(now);
    User user = users.findById(session.getUserId()).orElseThrow(AuthenticationService::invalidRefresh);
    return issueTokens(user, session, now);
  }

  @Transactional
  public void logout(String rawToken) {
    String tokenHash = OpaqueTokens.hash(rawToken);
    refreshTokens.findSessionIdByTokenHash(tokenHash)
        .flatMap(sessions::findByIdForUpdate)
        .ifPresent(session -> session.revoke(Instant.now()));
  }

  @Transactional(readOnly = true)
  public List<SessionView> activeSessions(UUID userId, UUID currentSessionId) {
    Instant activeSince = Instant.now().minus(properties.refreshTokenTtl());
    return sessions.findActiveByUserId(userId, activeSince).stream()
        .map(s -> new SessionView(
            s.getId(), s.getDeviceName(), s.getCreatedAt(), s.getLastUsedAt(), s.getId().equals(currentSessionId)))
        .toList();
  }

  @Transactional
  public void revokeSession(UUID userId, UUID sessionId) {
    AuthSession session = sessions.findByIdAndUserId(sessionId, userId)
        .filter(s -> !s.isRevoked())
        .orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND));
    session.revoke(Instant.now());
  }

  private AuthResult issueTokens(User user, AuthSession session, Instant now) {
    String refresh = OpaqueTokens.generate();
    Instant refreshExpiresAt = now.plus(properties.refreshTokenTtl());
    refreshTokens.save(new RefreshToken(session.getId(), OpaqueTokens.hash(refresh), now, refreshExpiresAt));
    IssuedAccessToken access = accessTokens.issue(user.getId(), session.getId(), now);
    return new AuthResult(user, access.value(), access.expiresAt(), refresh, refreshExpiresAt);
  }

  private static boolean passwordFits(String password) {
    return password.getBytes(StandardCharsets.UTF_8).length <= Password.MAX_BYTES;
  }

  private static String blankToNull(String value) {
    return value == null || value.isBlank() ? null : value.strip();
  }

  private static ApiException invalidRefresh() {
    return new ApiException(ErrorCode.INVALID_REFRESH_TOKEN);
  }

  public record AuthResult(
      User user, String accessToken, Instant accessTokenExpiresAt, String refreshToken, Instant refreshTokenExpiresAt) {}

  public record SessionView(UUID id, String deviceName, Instant createdAt, Instant lastUsedAt, boolean current) {}
}
