package app.spendly.api.card.repository

import app.spendly.api.card.domain.Card
import app.spendly.api.sharedaccount.domain.Ownership
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

internal const val CARD_OWNED =
    "((:#{#owner.personal} = true and c.sharedAccountId is null and c.userId = :#{#owner.userId}) " +
        "or c.sharedAccountId = :#{#owner.accountKey})"

interface CardRepository : JpaRepository<Card, UUID> {

    @Query("select c from Card c where c.id = :id and $CARD_OWNED")
    fun findOwned(id: UUID, owner: Ownership): Card?

    @Query("select c from Card c where $CARD_OWNED order by lower(c.name)")
    fun findAllOwned(owner: Ownership): List<Card>

    @Query("select c from Card c where $CARD_OWNED and c.archivedAt is null order by lower(c.name)")
    fun findActiveOwned(owner: Ownership): List<Card>

    @Query("select count(c) > 0 from Card c where $CARD_OWNED and c.archivedAt is null and lower(c.name) = lower(:name)")
    fun existsActiveName(owner: Ownership, name: String): Boolean

    @Query(
        "select count(c) > 0 from Card c where $CARD_OWNED and c.archivedAt is null " +
            "and lower(c.name) = lower(:name) and c.id <> :exceptId",
    )
    fun existsActiveNameExcept(owner: Ownership, name: String, exceptId: UUID): Boolean
}
