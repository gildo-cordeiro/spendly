package app.spendly.api.card.service

import app.spendly.api.card.repository.CardRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class CardInvoiceService(
    private val cards: CardRepository,
    private val installments: ExpenseInstallmentRepository,
) {

    @Transactional
    fun setPaid(owner: Ownership, cardId: UUID, month: YearMonth, paid: Boolean): Int {
        cards.findOwned(cardId, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
        val invoice = installments.findOfCardDueBetween(owner, cardId, month.atDay(1), month.atEndOfMonth())
        val now = Instant.now()
        return invoice.count { if (paid) it.markPaidWithInvoice(now) else it.markPendingIfPaidWithInvoice() }
    }
}
