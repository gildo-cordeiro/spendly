package app.spendly.api.sharedaccount.service

import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.config.SharedAccountProperties
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.InvitationStatus
import app.spendly.api.sharedaccount.domain.SharedAccount
import app.spendly.api.sharedaccount.domain.SharedAccountInvitation
import app.spendly.api.sharedaccount.domain.SharedAccountMember
import app.spendly.api.sharedaccount.event.InvitationCreated
import app.spendly.api.sharedaccount.repository.SharedAccountInvitationRepository
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import app.spendly.api.sharedaccount.repository.SharedAccountRepository
import app.spendly.api.user.domain.User
import app.spendly.api.user.normalizeEmail
import app.spendly.api.user.repository.UserRepository
import java.time.Instant
import java.util.UUID
import org.springframework.context.ApplicationEventPublisher
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val COUPLE_SIZE = 2

data class InvitationPreview(val accountName: String, val invitedByName: String, val expiresAt: Instant)

@Service
class SharedAccountInvitationService internal constructor(
    private val invitations: SharedAccountInvitationRepository,
    private val accounts: SharedAccountRepository,
    private val members: SharedAccountMemberRepository,
    private val users: UserRepository,
    private val sharedAccounts: SharedAccountService,
    private val properties: SharedAccountProperties,
    private val events: ApplicationEventPublisher,
) {

    @Transactional
    fun invite(userId: UUID, email: String): SharedAccountInvitation {
        val account = accountOf(userId)
        if (normalizeEmail(email) == normalizeEmail(user(userId).email)) {
            throw ApiException(ErrorCode.BAD_REQUEST, "Informe o e-mail da outra pessoa, não o seu.")
        }
        if (members.countBySharedAccountId(account.id) >= COUPLE_SIZE) {
            throw ApiException(ErrorCode.SHARED_ACCOUNT_FULL)
        }
        val now = Instant.now()
        val last = invitations.findFirstBySharedAccountIdOrderByCreatedAtDesc(account.id)
        if (last != null && last.createdAt.plus(properties.invitationCooldown).isAfter(now)) {
            throw ApiException(ErrorCode.INVITATION_TOO_SOON)
        }
        invitations.cancelPending(account.id, now)
        val token = OpaqueTokens.generate()
        val invitation = try {
            invitations.saveAndFlush(
                SharedAccountInvitation(
                    account.id,
                    userId,
                    normalizeEmail(email),
                    OpaqueTokens.hash(token),
                    now,
                    now.plus(properties.invitationTtl),
                ),
            )
        } catch (_: DataIntegrityViolationException) {
            throw ApiException(ErrorCode.INVITATION_TOO_SOON)
        }
        events.publishEvent(InvitationCreated(invitation.email, user(userId).name, account.name, token))
        return invitation
    }

    @Transactional(readOnly = true)
    fun pending(userId: UUID): List<SharedAccountInvitation> =
        invitations.findPending(accountOf(userId).id, Instant.now())

    @Transactional
    fun cancel(userId: UUID, invitationId: UUID) {
        val account = accountOf(userId)
        val invitation = invitations.findByIdAndSharedAccountId(invitationId, account.id)
            ?: throw ApiException(ErrorCode.NOT_FOUND)
        if (invitations.respond(invitation.id, InvitationStatus.CANCELED, Instant.now()) == 0) {
            throw ApiException(ErrorCode.NOT_FOUND)
        }
    }

    @Transactional(readOnly = true)
    fun inspect(userId: UUID, token: String): InvitationPreview {
        val invitation = usable(userId, token)
        val account = accounts.findByIdOrNull(invitation.sharedAccountId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        return InvitationPreview(
            account.name,
            user(invitation.invitedBy).name,
            invitation.expiresAt,
        )
    }

    @Transactional
    fun accept(userId: UUID, token: String): SharedAccountView {
        val invitation = usable(userId, token)
        if (members.findByUserId(userId) != null) throw ApiException(ErrorCode.ALREADY_IN_SHARED_ACCOUNT)
        if (members.countBySharedAccountId(invitation.sharedAccountId) >= COUPLE_SIZE) {
            throw ApiException(ErrorCode.SHARED_ACCOUNT_FULL)
        }
        val now = Instant.now()
        if (invitations.respond(invitation.id, InvitationStatus.ACCEPTED, now) == 0) {
            throw ApiException(ErrorCode.INVALID_INVITATION)
        }
        try {
            members.saveAndFlush(SharedAccountMember(invitation.sharedAccountId, userId, now))
        } catch (_: DataIntegrityViolationException) {
            throw ApiException(ErrorCode.ALREADY_IN_SHARED_ACCOUNT)
        }
        return sharedAccounts.find(userId)
    }

    @Transactional
    fun decline(userId: UUID, token: String) {
        val invitation = usable(userId, token)
        if (invitations.respond(invitation.id, InvitationStatus.DECLINED, Instant.now()) == 0) {
            throw ApiException(ErrorCode.INVALID_INVITATION)
        }
    }

    private fun usable(userId: UUID, token: String): SharedAccountInvitation {
        val invitation = invitations.findByTokenHash(OpaqueTokens.hash(token))
            ?: throw ApiException(ErrorCode.INVALID_INVITATION)
        val user = user(userId)
        val valid = invitation.status == InvitationStatus.PENDING &&
            invitation.expiresAt.isAfter(Instant.now()) &&
            user.isEmailVerified &&
            invitation.email == normalizeEmail(user.email)
        if (!valid) throw ApiException(ErrorCode.INVALID_INVITATION)
        return invitation
    }

    private fun accountOf(userId: UUID): SharedAccount {
        val membership = members.findByUserId(userId) ?: throw ApiException(ErrorCode.NOT_FOUND)
        return accounts.findByIdOrNull(membership.sharedAccountId) ?: throw ApiException(ErrorCode.NOT_FOUND)
    }

    private fun user(id: UUID): User = users.findByIdOrNull(id) ?: throw ApiException(ErrorCode.UNAUTHORIZED)
}
