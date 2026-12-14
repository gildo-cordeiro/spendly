package app.spendly.api.category

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import java.time.Instant
import java.util.UUID
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

private const val ACTIVE_NAME_UNIQUE_INDEX = "categories_user_active_name_key"

@Service
class CategoryService(private val categories: CategoryRepository) {

    @Transactional
    fun createDefaults(userId: UUID, now: Instant) {
        categories.saveAll(DEFAULT_CATEGORIES.map { Category(userId, it, now) })
    }

    @Transactional(readOnly = true)
    fun list(userId: UUID, includeArchived: Boolean): List<Category> =
        if (includeArchived) categories.findAllOfUser(userId) else categories.findActiveOfUser(userId)

    @Transactional(readOnly = true)
    fun get(userId: UUID, id: UUID): Category = find(userId, id)

    @Transactional
    fun create(userId: UUID, details: CategoryDetails): Category {
        ensureNameAvailable(userId, details.name, exceptId = null)
        return saveChecked { categories.saveAndFlush(Category(userId, details, Instant.now())) }
    }

    @Transactional
    fun update(userId: UUID, id: UUID, details: CategoryDetails): Category {
        val category = find(userId, id)
        if (!category.isArchived) ensureNameAvailable(userId, details.name, exceptId = id)
        category.update(details, Instant.now())
        return saveChecked { categories.saveAndFlush(category) }
    }

    @Transactional
    fun archive(userId: UUID, id: UUID): Category = find(userId, id).apply { archive(Instant.now()) }

    @Transactional
    fun unarchive(userId: UUID, id: UUID): Category {
        val category = find(userId, id)
        if (category.isArchived) ensureNameAvailable(userId, category.name, exceptId = id)
        category.unarchive(Instant.now())
        return saveChecked { categories.saveAndFlush(category) }
    }

    @Transactional
    fun delete(userId: UUID, id: UUID) {
        categories.delete(find(userId, id))
    }

    private fun find(userId: UUID, id: UUID): Category =
        categories.findByIdAndUserId(id, userId) ?: throw ApiException(ErrorCode.NOT_FOUND)

    private fun ensureNameAvailable(userId: UUID, name: String, exceptId: UUID?) {
        val taken = if (exceptId == null) {
            categories.existsActiveName(userId, name)
        } else {
            categories.existsActiveNameExcept(userId, name, exceptId)
        }
        if (taken) {
            throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
        }
    }

    private fun saveChecked(save: () -> Category): Category =
        try {
            save()
        } catch (e: DataIntegrityViolationException) {
            if (e.mostSpecificCause.message.orEmpty().contains(ACTIVE_NAME_UNIQUE_INDEX)) {
                throw ApiException(ErrorCode.CATEGORY_NAME_TAKEN)
            }
            throw e
        }
}
