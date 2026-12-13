package app.spendly.api.auth;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

interface AuthSessionRepository extends JpaRepository<AuthSession, UUID> {

  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select s from AuthSession s where s.id = :id")
  Optional<AuthSession> findByIdForUpdate(@Param("id") UUID id);

  @Query("""
      select s from AuthSession s
      where s.userId = :userId and s.revokedAt is null and s.lastUsedAt > :activeSince
      order by s.lastUsedAt desc
      """)
  List<AuthSession> findActiveByUserId(@Param("userId") UUID userId, @Param("activeSince") Instant activeSince);

  Optional<AuthSession> findByIdAndUserId(UUID id, UUID userId);
}
