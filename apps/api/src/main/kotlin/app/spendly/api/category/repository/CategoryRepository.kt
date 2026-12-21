package app.spendly.api.category.repository

import app.spendly.api.category.domain.Category
import app.spendly.api.category.domain.CategoryKind
import app.spendly.api.sharedaccount.domain.Ownership
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

internal const val CATEGORY_OWNED =
    "((:#{#owner.personal} = true and c.sharedAccountId is null and c.userId = :#{#owner.userId}) " +
        "or c.sharedAccountId = :#{#owner.accountKey})"

interface CategoryRepository : JpaRepository<Category, UUID> {

    @Query("select c from Category c where c.id = :id and $CATEGORY_OWNED")
    fun findOwned(id: UUID, owner: Ownership): Category?

    @Query("select c from Category c where $CATEGORY_OWNED and c.kind = :kind order by lower(c.name)")
    fun findAllOwned(owner: Ownership, kind: CategoryKind): List<Category>

    @Query(
        "select c from Category c where $CATEGORY_OWNED and c.kind = :kind and c.archivedAt is null " +
            "order by lower(c.name)",
    )
    fun findActiveOwned(owner: Ownership, kind: CategoryKind): List<Category>

    @Query(
        """
        select count(c) > 0 from Category c
        where $CATEGORY_OWNED and c.kind = :kind and c.archivedAt is null and lower(c.name) = lower(:name)
        """,
    )
    fun existsActiveName(owner: Ownership, name: String, kind: CategoryKind): Boolean

    @Query(
        """
        select count(c) > 0 from Category c
        where $CATEGORY_OWNED and c.kind = :kind and c.archivedAt is null and lower(c.name) = lower(:name)
          and c.id <> :exceptId
        """,
    )
    fun existsActiveNameExcept(owner: Ownership, name: String, kind: CategoryKind, exceptId: UUID): Boolean
}
