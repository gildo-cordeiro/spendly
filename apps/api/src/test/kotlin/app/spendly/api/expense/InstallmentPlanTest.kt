package app.spendly.api.expense

import app.spendly.api.expense.service.InstallmentPlan
import app.spendly.api.expense.service.PlannedInstallment
import java.time.LocalDate
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test

class InstallmentPlanTest {

    @Test
    fun `R$ 100 em 3x soma exatamente o total e o centavo que sobra vai para a 1a parcela`() {
        val plan = InstallmentPlan.of(10000, 3, LocalDate.parse("2026-12-15"))

        assertThat(plan.map { it.amountCents }).containsExactly(3334, 3333, 3333)
        assertThat(plan.sumOf { it.amountCents }).isEqualTo(10000)
        assertThat(plan.map { it.number }).containsExactly(1, 2, 3)
    }

    @Test
    fun `R$ 600 em 6x vira 6 parcelas de R$ 100 em meses seguidos`() {
        val plan = InstallmentPlan.of(60000, 6, LocalDate.parse("2026-12-10"))

        assertThat(plan.map { it.amountCents }).containsOnly(10000)
        assertThat(plan.map { it.dueDate.toString() })
            .containsExactly("2026-12-10", "2027-01-10", "2027-02-10", "2027-03-10", "2027-04-10", "2027-05-10")
    }

    @Test
    fun `fim de mes vira o ultimo dia dos meses mais curtos, inclusive em ano bissexto`() {
        val plan = InstallmentPlan.of(40000, 4, LocalDate.parse("2027-11-30"))

        assertThat(plan.map { it.dueDate.toString() })
            .containsExactly("2027-11-30", "2027-12-30", "2028-01-30", "2028-02-29")
        assertThat(InstallmentPlan.of(200, 2, LocalDate.parse("2027-01-31")).map { it.dueDate.toString() })
            .containsExactly("2027-01-31", "2027-02-28")
    }

    @Test
    fun `compra a vista tem uma parcela com o valor cheio`() {
        assertThat(InstallmentPlan.of(1999, 1, LocalDate.parse("2026-12-01")))
            .containsExactly(PlannedInstallment(1, 1999, LocalDate.parse("2026-12-01")))
    }

    @Test
    fun `recusa parcela sem pelo menos um centavo`() {
        assertThatThrownBy { InstallmentPlan.of(2, 3, LocalDate.parse("2026-12-01")) }
            .isInstanceOf(IllegalArgumentException::class.java)
    }
}
