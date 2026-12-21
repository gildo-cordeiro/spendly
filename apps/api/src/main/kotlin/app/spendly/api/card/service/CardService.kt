package app.spendly.api.card.service

import app.spendly.api.card.domain.Card
import app.spendly.api.card.domain.CardDetails
import app.spendly.api.card.repository.CardRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.util.UUID
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private val ACTIVE_NAME_UNIQUE_INDEXES = listOf("cards_user_active_name_key", "cards_shared_active_name_key")

@Service
class CardService(private val cards: CardRepository) {

    @Transactional(readOnly = true)
    fun list(owner: Ownership, includeArchived: Boolean): List<Card> =
        if (includeArchived) cards.findAllOwned(owner) else cards.findActiveOwned(owner)

    @Transactional(readOnly = true)
    fun get(owner: Ownership, id: UUID): Card = find(owner, id)

    @Transactional
    fun create(owner: Ownership, details: CardDetails): Card {
        if (cards.existsActiveName(owner, details.name)) throw ApiException(ErrorCode.CARD_NAME_TAKEN)
        return saveChecked { cards.saveAndFlush(Card(owner.userId, details, Instant.now(), owner.sharedAccountId)) }
    }

    @Transactional
    fun update(owner: Ownership, id: UUID, details: CardDetails): Card {
        val card = find(owner, id)
        if (!card.isArchived && cards.existsActiveNameExcept(owner, details.name, id)) {
            throw ApiException(ErrorCode.CARD_NAME_TAKEN)
        }
        card.update(details, Instant.now())
        return saveChecked { cards.saveAndFlush(card) }
    }

    @Transactional
    fun archive(owner: Ownership, id: UUID): Card = find(owner, id).also { it.archive(Instant.now()) }

    @Transactional
    fun unarchive(owner: Ownership, id: UUID): Card {
        val card = find(owner, id)
        if (card.isArchived && cards.existsActiveName(owner, card.name)) throw ApiException(ErrorCode.CARD_NAME_TAKEN)
        card.unarchive(Instant.now())
        return saveChecked { cards.saveAndFlush(card) }
    }

    private fun find(owner: Ownership, id: UUID): Card =
        cards.findOwned(id, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun saveChecked(save: () -> Card): Card =
        try {
            save()
        } catch (e: DataIntegrityViolationException) {
            if (ACTIVE_NAME_UNIQUE_INDEXES.any { e.mostSpecificCause.message.orEmpty().contains(it) }) {
                throw ApiException(ErrorCode.CARD_NAME_TAKEN)
            }
            throw e
        }
}
