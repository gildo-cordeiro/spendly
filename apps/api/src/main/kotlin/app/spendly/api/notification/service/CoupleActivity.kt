package app.spendly.api.notification.service

import java.util.UUID

sealed interface CoupleActivity {
    val actorId: UUID
    val sharedAccountId: UUID

    data class ExpenseAdded(
        override val actorId: UUID,
        override val sharedAccountId: UUID,
        val description: String,
        val amountCents: Long,
    ) : CoupleActivity

    data class IncomeAdded(
        override val actorId: UUID,
        override val sharedAccountId: UUID,
        val description: String,
        val amountCents: Long,
    ) : CoupleActivity

    data class InvoicePaid(
        override val actorId: UUID,
        override val sharedAccountId: UUID,
        val cardName: String,
        val amountCents: Long,
    ) : CoupleActivity
}
