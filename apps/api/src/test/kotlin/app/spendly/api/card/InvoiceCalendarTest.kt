package app.spendly.api.card

import app.spendly.api.card.domain.InvoiceCalendar
import app.spendly.api.expense.service.InstallmentPlan
import java.time.LocalDate
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class InvoiceCalendarTest {

    private fun due(purchase: String, closing: Int, due: Int) =
        InvoiceCalendar.firstDueDate(LocalDate.parse(purchase), closing, due).toString()

    @Test
    fun `compra antes do fechamento entra na fatura do mes e vence depois do fechamento`() {
        assertThat(due("2026-12-10", closing = 25, due = 30)).isEqualTo("2026-12-30")
    }

    @Test
    fun `compra no dia do fechamento ou depois entra na fatura seguinte`() {
        assertThat(due("2026-12-25", closing = 25, due = 30)).isEqualTo("2027-01-30")
        assertThat(due("2026-12-28", closing = 25, due = 30)).isEqualTo("2027-01-30")
    }

    @Test
    fun `vencimento menor que o fechamento cai no mes seguinte ao fechamento`() {
        assertThat(due("2026-12-10", closing = 25, due = 5)).isEqualTo("2027-01-05")
        assertThat(due("2026-12-26", closing = 25, due = 5)).isEqualTo("2027-02-05")
    }

    @Test
    fun `dia 31 vira o ultimo dia de meses mais curtos, inclusive em ano bissexto`() {
        assertThat(due("2027-01-10", closing = 20, due = 31)).isEqualTo("2027-01-31")
        assertThat(due("2027-02-10", closing = 20, due = 31)).isEqualTo("2027-02-28")
        assertThat(due("2028-02-10", closing = 20, due = 31)).isEqualTo("2028-02-29")
        assertThat(due("2027-02-28", closing = 31, due = 10)).isEqualTo("2027-04-10")
    }

    @Test
    fun `parcelas seguem o dia de vencimento do cartao sem derivar apos mes curto`() {
        val plan = InstallmentPlan.of(30000, 3, LocalDate.parse("2027-01-31"), dueDay = 31)
        assertThat(plan.map { it.dueDate.toString() }).containsExactly("2027-01-31", "2027-02-28", "2027-03-31")
    }

    @Test
    fun `proximo vencimento e hoje ou o do mes seguinte, com dia 31 ajustado`() {
        fun next(today: String, dueDay: Int) = InvoiceCalendar.nextDueDate(LocalDate.parse(today), dueDay).toString()

        assertThat(next("2026-12-05", 5)).isEqualTo("2026-12-05")
        assertThat(next("2026-12-06", 5)).isEqualTo("2027-01-05")
        assertThat(next("2026-12-22", 31)).isEqualTo("2026-12-31")
        assertThat(next("2027-01-31", 10)).isEqualTo("2027-02-10")
        assertThat(next("2027-02-01", 31)).isEqualTo("2027-02-28")
    }
}
