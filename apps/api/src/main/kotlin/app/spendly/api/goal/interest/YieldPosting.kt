package app.spendly.api.goal.interest

import java.time.YearMonth
import java.util.UUID

sealed interface YieldPosting {

    data class Posted(
        val goalId: UUID,
        val ownerId: UUID,
        val sharedAccountId: UUID?,
        val month: YearMonth,
        val amountCents: Long,
        val savedCents: Long,
        val cdiPercent: Int,
    ) : YieldPosting

    data object NotReady : YieldPosting

    data object Skipped : YieldPosting
}
