package app.spendly.api.sharedaccount.repository

import app.spendly.api.sharedaccount.domain.SharedAccount
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository

interface SharedAccountRepository : JpaRepository<SharedAccount, UUID>
