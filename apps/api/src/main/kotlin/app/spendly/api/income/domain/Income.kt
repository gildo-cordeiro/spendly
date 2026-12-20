package app.spendly.api.income.domain

import jakarta.persistence.AttributeConverter
import jakarta.persistence.Column
import jakarta.persistence.Convert
import jakarta.persistence.Converter
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID

@Entity
@Table(name = "incomes")
class Income(
    userId: UUID,
    details: IncomeDetails,
    now: Instant,
) {
    @Column(name = "user_id", nullable = false, updatable = false)
    var userId: UUID = userId
        protected set

    @Column(nullable = false)
    var description: String = details.description
        protected set

    @Column(name = "amount_cents", nullable = false)
    var amountCents: Long = details.amountCents
        protected set

    @Column(name = "income_date", nullable = false)
    var date: LocalDate = details.date
        protected set

    @Convert(converter = ReferenceMonthConverter::class)
    @Column(name = "reference_month", nullable = false)
    var referenceMonth: YearMonth = details.referenceMonth
        protected set

    @Id
    var id: UUID = UUID.randomUUID()
        protected set

    @Column(name = "created_at", nullable = false)
    var createdAt: Instant = now
        protected set

    @Column(name = "updated_at", nullable = false)
    var updatedAt: Instant = now
        protected set

    fun update(details: IncomeDetails, now: Instant) {
        description = details.description
        amountCents = details.amountCents
        date = details.date
        referenceMonth = details.referenceMonth
        updatedAt = now
    }
}

data class IncomeDetails(
    val description: String,
    val amountCents: Long,
    val date: LocalDate,
    val referenceMonth: YearMonth,
)

@Converter
class ReferenceMonthConverter : AttributeConverter<YearMonth, LocalDate> {
    override fun convertToDatabaseColumn(attribute: YearMonth?): LocalDate? = attribute?.atDay(1)

    override fun convertToEntityAttribute(dbData: LocalDate?): YearMonth? = dbData?.let(YearMonth::from)
}
