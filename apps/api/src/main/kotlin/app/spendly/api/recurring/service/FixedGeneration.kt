package app.spendly.api.recurring.service

import app.spendly.api.sharedaccount.domain.Ownership
import java.time.YearMonth
import org.springframework.stereotype.Component

@Component
class FixedGeneration(
    private val fixedExpenses: FixedExpenseService,
    private val fixedIncomes: FixedIncomeService,
) {

    fun ensureGenerated(owner: Ownership, through: YearMonth? = null) {
        fixedExpenses.generateDue(owner, through)
        fixedIncomes.generateDue(owner, through)
    }
}
