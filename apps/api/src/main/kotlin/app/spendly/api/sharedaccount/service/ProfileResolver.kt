package app.spendly.api.sharedaccount.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import app.spendly.api.sharedaccount.domain.Profile
import app.spendly.api.sharedaccount.repository.SharedAccountMemberRepository
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class ProfileResolver(private val members: SharedAccountMemberRepository) {

    @Transactional(readOnly = true)
    fun resolve(userId: UUID, profile: Profile): Ownership = when (profile) {
        Profile.PERSONAL -> Ownership.personal(userId)
        Profile.COUPLE -> Ownership(
            userId,
            members.findByUserId(userId)?.sharedAccountId
                ?: throw ApiException(ErrorCode.FORBIDDEN, "Você não participa de uma conta compartilhada."),
        )
    }
}
