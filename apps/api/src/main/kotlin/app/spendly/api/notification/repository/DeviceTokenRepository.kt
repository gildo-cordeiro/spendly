package app.spendly.api.notification.repository

import app.spendly.api.notification.domain.DeviceToken
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

interface DeviceTokenRepository : JpaRepository<DeviceToken, UUID> {

    fun findByUserIdIn(userIds: Collection<UUID>): List<DeviceToken>

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from DeviceToken d where d.token = :token")
    fun deleteByToken(token: String): Int

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from DeviceToken d where d.token = :token and d.userId = :userId")
    fun deleteOfUser(userId: UUID, token: String): Int
}
