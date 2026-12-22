package app.spendly.api.oauth

import jakarta.persistence.LockModeType
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Query

internal interface OAuthClientRepository : JpaRepository<OAuthClient, UUID>

internal interface OAuthAuthorizationCodeRepository : JpaRepository<OAuthAuthorizationCode, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select c from OAuthAuthorizationCode c where c.codeHash = :codeHash")
    fun findByCodeHashForUpdate(codeHash: String): OAuthAuthorizationCode?
}
