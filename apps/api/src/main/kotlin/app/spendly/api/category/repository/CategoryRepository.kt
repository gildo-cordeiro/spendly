package app.spendly.api.category.repository

import app.spendly.api.category.domain.Category
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query

interface CategoryRepository : JpaRepository<Category, UUID> {

    fun findByIdAndUserId(id: UUID, userId: UUID): Category?

    @Query("select c from Category c where c.userId = :userId order by lower(c.name)")
    fun findAllOfUser(userId: UUID): List<Category>

    @Query(
        "select c from Category c where c.userId = :userId and c.archivedAt is null order by lower(c.name)",
    )
    fun findActiveOfUser(userId: UUID): List<Category>

    @Query(
        """
        select count(c) > 0 from Category c
        where c.userId = :userId and c.archivedAt is null and lower(c.name) = lower(:name)
        """,
    )
    fun existsActiveName(userId: UUID, name: String): Boolean

    @Query(
        """
        select count(c) > 0 from Category c
        where c.userId = :userId and c.archivedAt is null and lower(c.name) = lower(:name) and c.id <> :exceptId
        """,
    )
    fun existsActiveNameExcept(userId: UUID, name: String, exceptId: UUID): Boolean
}
