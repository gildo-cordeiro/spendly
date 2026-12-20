package app.spendly.api.sharedaccount.repository

import app.spendly.api.sharedaccount.domain.SharedAccountMember
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository

interface SharedAccountMemberRepository : JpaRepository<SharedAccountMember, UUID> {

    fun findByUserId(userId: UUID): SharedAccountMember?

    fun countBySharedAccountId(sharedAccountId: UUID): Long

    fun findBySharedAccountIdOrderByJoinedAt(sharedAccountId: UUID): List<SharedAccountMember>
}
