package app.spendly.api.auth;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

interface EmailVerificationTokenRepository extends JpaRepository<EmailVerificationToken, UUID> {

  Optional<EmailVerificationToken> findByTokenHash(String tokenHash);

  Optional<EmailVerificationToken> findFirstByUserIdOrderByCreatedAtDesc(UUID userId);

  @Modifying
  @Query("""
      update EmailVerificationToken t set t.usedAt = :now
      where t.tokenHash = :tokenHash and t.usedAt is null and t.expiresAt > :now
      """)
  int consume(@Param("tokenHash") String tokenHash, @Param("now") Instant now);

  @Modifying
  @Query("delete from EmailVerificationToken t where t.userId = :userId and t.usedAt is null")
  void deleteUnusedByUserId(@Param("userId") UUID userId);
}
