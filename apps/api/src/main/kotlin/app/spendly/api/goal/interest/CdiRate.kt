package app.spendly.api.goal.interest

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import java.math.BigDecimal
import java.time.LocalDate

@Entity
@Table(name = "cdi_rates")
class CdiRate(
    @Id @Column(name = "rate_date") var date: LocalDate,
    @Column(name = "daily_rate", nullable = false) var dailyRate: BigDecimal,
)
