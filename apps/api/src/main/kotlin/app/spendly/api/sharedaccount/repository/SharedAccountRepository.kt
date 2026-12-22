package app.spendly.api.sharedaccount.repository

import app.spendly.api.sharedaccount.domain.SharedAccount
import jakarta.persistence.LockModeType
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Lock
import org.springframework.data.jpa.repository.Query

interface SharedAccountRepository : JpaRepository<SharedAccount, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a.id from SharedAccount a where a.id = :id")
    fun lockById(id: UUID): UUID?
}
