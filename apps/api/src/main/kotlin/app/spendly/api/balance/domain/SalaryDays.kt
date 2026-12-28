package app.spendly.api.balance.domain

import app.spendly.api.persistence.UuidEntity
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Table
import java.util.UUID

@Entity
@Table(name = "salary_days")
class SalaryDays(userId: UUID, sharedAccountId: UUID?, days: List<Int>) : UuidEntity() {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(name = "shared_account_id", updatable = false)
    var sharedAccountId: UUID? = sharedAccountId
        protected set

    @Column(name = "days", nullable = false)
    private var encoded: String = days.joinToString(",")

    val days: List<Int> get() = encoded.split(",").map(String::toInt)

    fun replace(days: List<Int>) {
        encoded = days.joinToString(",")
    }
}
