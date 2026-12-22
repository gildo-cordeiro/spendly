package app.spendly.api.persistence

import jakarta.persistence.Id
import jakarta.persistence.MappedSuperclass
import jakarta.persistence.PostLoad
import jakarta.persistence.PostPersist
import jakarta.persistence.Transient
import java.util.UUID
import org.springframework.data.domain.Persistable

@MappedSuperclass
abstract class UuidEntity : Persistable<UUID> {

    @Id
    private val id: UUID = UUID.randomUUID()

    @Transient
    private var persisted: Boolean = false

    override fun getId(): UUID = id

    override fun isNew(): Boolean = !persisted

    @PostPersist
    @PostLoad
    fun markPersisted() {
        persisted = true
    }
}
