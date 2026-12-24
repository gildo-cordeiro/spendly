package app.spendly.api.notification.repository

import app.spendly.api.notification.domain.DeviceToken
import java.time.Instant
import java.util.UUID
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Modifying
import org.springframework.data.jpa.repository.Query

interface DeviceTokenRepository : JpaRepository<DeviceToken, UUID> {

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(
        """
        insert into device_tokens (id, user_id, token, registered_at)
        values (:id, :userId, :token, :now)
        on conflict (token) do update set user_id = excluded.user_id, registered_at = excluded.registered_at
        """,
        nativeQuery = true,
    )
    fun upsert(id: UUID, userId: UUID, token: String, now: Instant)

    fun findByUserIdIn(userIds: Collection<UUID>): List<DeviceToken>

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from DeviceToken d where d.token = :token")
    fun deleteByToken(token: String): Int

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from DeviceToken d where d.token = :token and d.userId = :userId")
    fun deleteOfUser(userId: UUID, token: String): Int
}
