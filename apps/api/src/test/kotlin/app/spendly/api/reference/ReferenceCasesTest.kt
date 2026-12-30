package app.spendly.api.reference

import app.spendly.api.balance.service.SalaryDaysService
import app.spendly.api.card.domain.InvoiceCalendar
import app.spendly.api.expense.service.InstallmentPlan
import app.spendly.api.goal.domain.ContributionKind
import app.spendly.api.goal.interest.Movement
import app.spendly.api.goal.interest.ReserveYieldCalculator
import app.spendly.api.planning.domain.PlanDetails
import app.spendly.api.summary.service.BasisPoints
import java.math.BigDecimal
import java.time.LocalDate
import java.util.TreeMap
import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.within
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.CsvFileSource

/**
 * Casos de referência em os CSV de src/test/resources/reference. Os resultados esperados foram calculados à parte, com
 * aritmética inteira e calendário de Python, e não copiados da saída do código (docs/calculos-referencia.md).
 */
class ReferenceCasesTest {

    private fun ints(text: String) = text.split(",").map { it.toInt() }

    private fun longs(text: String) = text.split(",").map { it.toLong() }

    @ParameterizedTest(name = "{0}")
    @CsvFileSource(resources = ["/reference/installments.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `parcelas somam o total, a sobra vai para a primeira e os vencimentos seguem o calendario`(
        name: String,
        totalCents: Long,
        count: Int,
        firstDue: LocalDate,
        dueDay: Int?,
        amounts: String,
        dueDates: String,
    ) {
        val plan = InstallmentPlan.of(totalCents, count, firstDue, dueDay)

        assertThat(plan.map { it.amountCents }).containsExactlyElementsOf(longs(amounts))
        assertThat(plan.map { it.dueDate.toString() }).containsExactlyElementsOf(dueDates.split(","))
        assertThat(plan.sumOf { it.amountCents }).isEqualTo(totalCents)
        assertThat(plan.map { it.number }).containsExactlyElementsOf((1..count).toList())
    }

    @ParameterizedTest(name = "compra {0}, fecha dia {1}, vence dia {2}")
    @CsvFileSource(resources = ["/reference/invoices.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `compra de cartao cai na fatura certa e vence no primeiro dia de vencimento depois do fechamento`(
        purchase: LocalDate,
        closingDay: Int,
        dueDay: Int,
        expected: LocalDate,
    ) {
        assertThat(InvoiceCalendar.firstDueDate(purchase, closingDay, dueDay)).isEqualTo(expected)
    }

    @ParameterizedTest(name = "renda {0} em {1}/{2}/{3} pontos-base")
    @CsvFileSource(resources = ["/reference/plans.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `plano 50-30-20 divide a renda, o resto da divisao fica nas necessidades e a soma fecha`(
        incomeCents: Long,
        needsBasisPoints: Int,
        wantsBasisPoints: Int,
        savingsBasisPoints: Int,
        needs: Long,
        wants: Long,
        savings: Long,
    ) {
        val plan = PlanDetails(needsBasisPoints, wantsBasisPoints, savingsBasisPoints)
        val planned = plan.plannedCents(incomeCents).values.toList()

        assertThat(planned).containsExactly(needs, wants, savings)
        assertThat(planned.sum()).isEqualTo(incomeCents)
        assertThat(plan.spendingCeilingCents(incomeCents)).isEqualTo(needs + wants)
    }

    @ParameterizedTest(name = "{0}")
    @CsvFileSource(resources = ["/reference/shares.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `participacoes em pontos-base pelo maior resto somam 100 por cento`(values: String, expected: String) {
        val shares = BasisPoints.distribute(longs(values))

        assertThat(shares).containsExactlyElementsOf(ints(expected))
        if (longs(values).sum() > 0) assertThat(shares.sum()).isEqualTo(10_000)
    }

    @ParameterizedTest(name = "dias {0} depois de {1}")
    @CsvFileSource(resources = ["/reference/paydays.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `proximo salario e o primeiro dia de pagamento depois da data, ajustando meses curtos`(
        days: String,
        date: LocalDate,
        expected: LocalDate,
    ) {
        assertThat(SalaryDaysService.paydayAfter(ints(days), date)).isEqualTo(expected)
    }

    @ParameterizedTest(name = "resgate {0} dias depois do deposito")
    @CsvFileSource(resources = ["/reference/reserve-yield.csv"], delimiter = ';', numLinesToSkip = 1)
    fun `rendimento da reserva com IOF regressivo e IR por faixa de prazo`(
        ageDays: Int,
        gross: Long,
        iof: Long,
        ir: Long,
        net: Long,
    ) {
        val start = LocalDate.of(2026, 6, 1)
        val today = start.plusDays(ageDays.toLong())
        val rates = TreeMap<LocalDate, BigDecimal>()
        generateSequence(start) { it.plusDays(1) }.takeWhile { !it.isAfter(today) }.forEach { rates[it] = BigDecimal("0.0005") }

        val estimate = ReserveYieldCalculator.estimate(
            listOf(Movement(start, 1_000_000, ContributionKind.DEPOSIT)), 100, rates, today,
        )!!

        assertThat(estimate.grossCents).isCloseTo(gross, within(1L))
        assertThat(estimate.iofCents).isCloseTo(iof, within(1L))
        assertThat(estimate.irCents).isCloseTo(ir, within(1L))
        assertThat(estimate.netCents).isCloseTo(net, within(2L))
    }
}
