package app.spendly.api.auth.repository

import app.spendly.api.auth.domain.RefreshToken
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

internal interface RefreshTokenRepository : JpaRepository<RefreshToken, UUID> {

    fun findByTokenHash(tokenHash: String): RefreshToken?

    @Query("select t.sessionId from RefreshToken t where t.tokenHash = :tokenHash")
    fun findSessionIdByTokenHash(tokenHash: String): UUID?
}
