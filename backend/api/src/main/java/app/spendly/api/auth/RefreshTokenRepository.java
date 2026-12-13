package app.spendly.api.auth;

import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

interface RefreshTokenRepository extends JpaRepository<RefreshToken, UUID> {

  Optional<RefreshToken> findByTokenHash(String tokenHash);

  @Query("select t.sessionId from RefreshToken t where t.tokenHash = :tokenHash")
  Optional<UUID> findSessionIdByTokenHash(@Param("tokenHash") String tokenHash);
}
