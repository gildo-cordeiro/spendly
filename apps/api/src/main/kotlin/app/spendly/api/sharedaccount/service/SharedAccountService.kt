package app.spendly.api.sharedaccount.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.category.service.CategoryService
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.domain.SharedAccount
import app.spendly.api.sharedaccount.domain.SharedAccountMember
import app.spendly.api.sharedaccount.repository.SharedAccountInvitationRepository
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import app.spendly.api.sharedaccount.repository.SharedAccountRepository
import app.spendly.api.user.domain.User
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.util.UUID
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

data class SharedAccountMemberView(val member: SharedAccountMember, val user: User)

data class SharedAccountView(val account: SharedAccount, val members: List<SharedAccountMemberView>)

@Service
class SharedAccountService(
    private val accounts: SharedAccountRepository,
    private val members: SharedAccountMemberRepository,
    private val invitations: SharedAccountInvitationRepository,
    private val users: UserRepository,
    private val categories: CategoryService,
    private val purger: SharedAccountPurger,
) {

    @Transactional(readOnly = true)
    fun find(userId: UUID): SharedAccountView {
        val membership = members.findByUserId(userId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        return view(membership.sharedAccountId)
    }

    @Transactional
    fun create(userId: UUID, name: String): SharedAccountView {
        if (members.findByUserId(userId) != null) throw ApiException(ErrorCode.ALREADY_IN_SHARED_ACCOUNT)
        val now = Instant.now()
        val account = accounts.save(SharedAccount(name, userId, now))
        try {
            members.saveAndFlush(SharedAccountMember(account.id, userId, now))
        } catch (_: DataIntegrityViolationException) {
            throw ApiException(ErrorCode.ALREADY_IN_SHARED_ACCOUNT)
        }
        categories.createDefaults(Ownership(userId, account.id), now)
        return view(account.id)
    }

    @Transactional
    fun leave(userId: UUID) {
        val membership = members.findByUserId(userId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        accounts.lockById(membership.sharedAccountId)
        invitations.cancelPendingBy(membership.sharedAccountId, userId, Instant.now())
        members.delete(membership)
        members.flush()
        if (members.countBySharedAccountId(membership.sharedAccountId) == 0L) purger.purge(membership.sharedAccountId)
    }

    private fun view(accountId: UUID): SharedAccountView {
        val account = accounts.findByIdOrNull(accountId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        val accountMembers = members.findBySharedAccountIdOrderByJoinedAt(accountId)
        val usersById = users.findAllById(accountMembers.map { it.userId }).associateBy { it.id }
        return SharedAccountView(account, accountMembers.map { SharedAccountMemberView(it, usersById.getValue(it.userId)) })
    }
}
