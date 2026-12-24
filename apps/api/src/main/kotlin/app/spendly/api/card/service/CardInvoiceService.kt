package app.spendly.api.card.service

import app.spendly.api.card.domain.InvoiceCalendar
import app.spendly.api.card.repository.CardRepository
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.expense.repository.ExpenseInstallmentRepository
import app.spendly.api.notification.service.CoupleActivity
import app.spendly.api.notification.service.CoupleActivityRecorder
import app.spendly.api.sharedaccount.domain.Ownership
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class CardInvoiceService(
    private val cards: CardRepository,
    private val installments: ExpenseInstallmentRepository,
    private val coupleActivity: CoupleActivityRecorder,
) {

    @Transactional
    fun setPaid(owner: Ownership, cardId: UUID, month: YearMonth, paid: Boolean): Int {
        val card = cards.findOwned(cardId, owner) ?: throw ApiException(ErrorCode.NOT_FOUND)
        val invoice = installments.findOfCardDueBetween(owner, cardId, month.atDay(1), month.atEndOfMonth())
        val now = Instant.now()
        val changed = invoice.count { if (paid) it.markPaidWithInvoice(now) else it.markPendingIfPaidWithInvoice() }
        val sharedAccountId = owner.sharedAccountId
        if (paid && changed > 0 && sharedAccountId != null) {
            coupleActivity.record(
                CoupleActivity.InvoicePaid(owner.userId, sharedAccountId, card.name, invoice.sumOf { it.amountCents }),
            )
        }
        return changed
    }

    @Transactional(readOnly = true)
    fun list(owner: Ownership, today: LocalDate): List<CardInvoice> {
        val limits = cards.findActiveOwned(owner).associate {
            it.id to YearMonth.from(InvoiceCalendar.nextDueDate(today, it.dueDay))
        }
        if (limits.isEmpty()) return emptyList()
        val rows = installments.findCardInstallments(
            owner,
            limits.values.max().atEndOfMonth(),
            YearMonth.from(today).minusMonths(1).atDay(1),
        )
        return rows
            .filter { row -> limits[row.cardId]?.let { YearMonth.from(row.dueDate) <= it } == true }
            .groupBy { it.cardId to YearMonth.from(it.dueDate) }
            .map { (key, group) ->
                CardInvoice(
                    cardId = key.first,
                    month = key.second,
                    dueDate = group.minOf { it.dueDate },
                    amountCents = group.sumOf { it.amountCents },
                    paid = group.all { it.paidAt != null },
                )
            }
            .sortedWith(compareBy({ it.cardId }, { it.month }))
    }
}

data class CardInvoice(
    val cardId: UUID,
    val month: YearMonth,
    val dueDate: LocalDate,
    val amountCents: Long,
    val paid: Boolean,
)
