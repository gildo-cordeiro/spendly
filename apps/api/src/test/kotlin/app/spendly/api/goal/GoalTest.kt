package app.spendly.api.goal

import app.spendly.api.TestcontainersConfig
import app.spendly.api.config.UserTimeZone
import app.spendly.api.job.JobAuthorizer
import java.time.LocalDate
import java.time.YearMonth
import java.util.UUID
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.context.annotation.Primary
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.ResultActionsDsl
import org.springframework.test.web.servlet.delete
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import org.springframework.test.web.servlet.put
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, GoalTest.JobTestConfig::class)
class GoalTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    @TestConfiguration
    class JobTestConfig {
        @Bean
        @Primary
        fun testJobAuthorizer() = JobAuthorizer { token, _ -> token == "token-de-teste" }
    }

    private lateinit var gildo: UUID
    private lateinit var parceira: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        parceira = register("Parceira", "parceira@example.com")
    }

    @AfterEach
    fun clean() {
        listOf(
            "goal_contributions", "goals", "cdi_rates", "expense_installments", "expenses", "incomes",
            "monthly_plans", "categories", "shared_account_invitations", "shared_account_members",
            "shared_accounts", "refresh_tokens", "auth_sessions", "email_verification_tokens", "users",
        ).forEach { jdbc.update("delete from $it") }
    }

    @Test
    fun `cria meta, registra aportes e acompanha o progresso`() {
        val id = createGoal(gildo, "Viagem", 100000, "2099-01-01")

        contribute(gildo, id, 25000, "2026-12-01").andExpect {
            status { isCreated() }
            jsonPath("$.goal.savedCents") { value(25000) }
            jsonPath("$.goal.remainingCents") { value(75000) }
            jsonPath("$.goal.progressBasisPoints") { value(2500) }
            jsonPath("$.goal.status") { value("IN_PROGRESS") }
            jsonPath("$.contributions[0].registeredByName") { value("Gildo") }
        }

        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].savedCents") { value(25000) }
        }
    }

    @Test
    fun `meta atingida limita o progresso a 100 por cento`() {
        val id = createGoal(gildo, "Reserva", 50000, null)
        contribute(gildo, id, 40000, "2026-12-01")
        contribute(gildo, id, 30000, "2026-12-02").andExpect {
            jsonPath("$.goal.progressBasisPoints") { value(10000) }
            jsonPath("$.goal.remainingCents") { value(0) }
            jsonPath("$.goal.status") { value("ACHIEVED") }
        }
    }

    @Test
    fun `prazo vencido sem atingir a meta fica atrasada`() {
        val past = LocalDate.now().minusDays(3).toString()
        val id = createGoal(gildo, "Curso", 50000, past)
        contribute(gildo, id, 10000, "2026-12-01").andExpect { jsonPath("$.goal.status") { value("OVERDUE") } }
    }

    @Test
    fun `remover aporte devolve o progresso`() {
        val id = createGoal(gildo, "Carro", 100000, null)
        val body = contribute(gildo, id, 20000, "2026-12-01").andReturn().response.contentAsString
        val contributionId = json.readTree(body)["contributions"][0]["id"].asString()

        mvc.delete("/v1/goals/$id/contributions/$contributionId") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.savedCents") { value(0) }
            jsonPath("$.contributions.length()") { value(0) }
        }
        mvc.delete("/v1/goals/$id/contributions/$contributionId") { with(asUser(gildo)) }
            .andExpect { status { isNotFound() } }
    }

    @Test
    fun `altera nome, valor e prazo`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        mvc.put("/v1/goals/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Viagem ao Chile","targetCents":200000,"deadline":"2099-06-01"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.goal.name") { value("Viagem ao Chile") }
            jsonPath("$.goal.targetCents") { value(200000) }
            jsonPath("$.goal.deadline") { value("2099-06-01") }
        }
    }

    @Test
    fun `meta arquivada some da lista, nao aceita aportes e pode ser reativada`() {
        val id = createGoal(gildo, "Antiga", 100000, null)
        contribute(gildo, id, 10000, "2026-12-01")

        mvc.post("/v1/goals/$id/archive") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.archived") { value(true) }
        }
        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/goals?includeArchived=true") { with(asUser(gildo)) }
            .andExpect { jsonPath("$.length()") { value(1) } }
        contribute(gildo, id, 100, "2026-12-02").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("GOAL_ARCHIVED") }
        }

        mvc.post("/v1/goals/$id/unarchive") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.goal.archived") { value(false) }
            jsonPath("$.goal.savedCents") { value(10000) }
        }
        contribute(gildo, id, 100, "2026-12-02").andExpect { status { isCreated() } }
    }

    @Test
    fun `valida os dados`() {
        listOf(
            """{"name":"","targetCents":1000}""",
            """{"name":"X","targetCents":0}""",
            """{"name":"X"}""",
        ).forEach { body ->
            mvc.post("/v1/goals") {
                with(asUser(gildo))
                contentType = MediaType.APPLICATION_JSON
                content = body
            }.andExpect { status { isBadRequest() } }
        }
        val id = createGoal(gildo, "Ok", 1000, null)
        contribute(gildo, id, 0, "2026-12-01").andExpect { status { isBadRequest() } }
        mvc.post("/v1/goals/$id/contributions") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents":100}"""
        }.andExpect { status { isBadRequest() } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/goals").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `metas pessoais sao privadas e a do casal e vista pelos dois`() {
        val personal = createGoal(gildo, "Minha", 1000, null)
        mvc.get("/v1/goals/$personal") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
        contribute(parceira, personal, 100, "2026-12-01").andExpect { status { isNotFound() } }

        val accountId = UUID.fromString(
            json.readTree(
                mvc.post("/v1/shared-account") {
                    with(asUser(gildo))
                    contentType = MediaType.APPLICATION_JSON
                    content = """{"name": "Casa"}"""
                }.andReturn().response.contentAsString,
            )["id"].asString(),
        )
        jdbc.update(
            "insert into shared_account_members (id, shared_account_id, user_id, joined_at) values (?, ?, ?, now())",
            UUID.randomUUID(), accountId, parceira,
        )

        val couple = createGoal(gildo, "Casa propria", 500000, null, "COUPLE")
        contribute(parceira, couple, 30000, "2026-12-03", "COUPLE").andExpect {
            status { isCreated() }
            jsonPath("$.contributions[0].registeredByName") { value("Parceira") }
        }
        mvc.get("/v1/goals?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].savedCents") { value(30000) }
        }
        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].name") { value("Minha") }
        }
        mvc.get("/v1/goals/$personal?profile=COUPLE") { with(asUser(gildo)) }
            .andExpect { status { isNotFound() } }
    }

    @Test
    fun `guardar reduz o saldo do mes e retirar devolve, sem virar despesa nem receita`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        contribute(gildo, id, 30000, "2026-12-05")
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.totalCents") { value(0) }
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.transfersCents") { value(30000) }
            jsonPath("$.availableBalanceCents") { value(-30000) }
        }
        withdraw(gildo, id, 10000, "2026-12-10", "Conserto do carro").andExpect {
            status { isCreated() }
            jsonPath("$.goal.savedCents") { value(20000) }
            jsonPath("$.contributions[0].amountCents") { value(-10000) }
            jsonPath("$.contributions[0].note") { value("Conserto do carro") }
        }
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.transfersCents") { value(20000) }
            jsonPath("$.availableBalanceCents") { value(-20000) }
        }
        withdraw(gildo, id, 20001, "2026-12-11", null).andExpect { status { isConflict() } }
    }

    @Test
    fun `previsao do mes mostra o guardado em metas e fecha com a receita`() {
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário", "amountCents": 100000, "date": "2026-12-05"}"""
        }.andExpect { status { isCreated() } }
        val id = createGoal(gildo, "Viagem", 100000, null)
        contribute(gildo, id, 30000, "2026-12-05")

        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.forecast.transfersCents") { value(30000) }
            jsonPath("$.forecast.balanceCents") { value(70000) }
            jsonPath("$.forecast.shares.transfersBasisPoints") { value(3000) }
            jsonPath("$.forecast.shares.balanceBasisPoints") { value(7000) }
        }
    }

    @Test
    fun `retirada liquida de meta nao ocupa fatia na previsao e soma ao saldo`() {
        mvc.post("/v1/incomes") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description": "Salário", "amountCents": 100000, "date": "2026-12-05"}"""
        }.andExpect { status { isCreated() } }
        val id = createGoal(gildo, "Viagem", 100000, null)
        contribute(gildo, id, 30000, "2026-11-05")
        withdraw(gildo, id, 10000, "2026-12-10", null)

        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.forecast.transfersCents") { value(-10000) }
            jsonPath("$.forecast.balanceCents") { value(110000) }
            jsonPath("$.forecast.shares.transfersBasisPoints") { value(0) }
            jsonPath("$.forecast.shares.balanceBasisPoints") { value(10000) }
        }
    }

    @Test
    fun `aportes antigos nao mexem no saldo do mes`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        contribute(gildo, id, 30000, "2026-12-05")
        jdbc.update("update goal_contributions set affects_balance = false")
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.transfersCents") { value(0) }
        }
    }

    @Test
    fun `so uma reserva de emergencia ativa por perfil`() {
        val first = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        mvc.get("/v1/goals/$first") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.goal.emergencyReserve") { value(true) }
            jsonPath("$.goal.reserveTargetMonths") { value(6) }
        }
        postReserve(gildo, "Outra", 600000, "PERSONAL").andExpect { status { isConflict() } }
        mvc.post("/v1/goals/$first/archive") { with(asUser(gildo)) }
        val second = createReserve(gildo, "Outra", 600000, "PERSONAL")
        mvc.post("/v1/goals/$first/unarchive") { with(asUser(gildo)) }.andExpect { status { isConflict() } }
        mvc.get("/v1/goals/$second") { with(asUser(gildo)) }.andExpect { status { isOk() } }
    }

    @Test
    fun `reserva calcula o alvo e a cobertura pelos gastos essenciais`() {
        val month = java.time.YearMonth.now(app.spendly.api.config.UserTimeZone.zone).minusMonths(1)
        val categoryId = jdbc.queryForObject(
            "select id from categories where user_id = ? and budget_group = 'NEEDS' limit 1",
            UUID::class.java,
            gildo,
        )
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Aluguel","amountCents":300000,"categoryId":"$categoryId",
                 "paymentMethod":"PIX","date":"${month.atDay(5)}","installmentCount":1}
            """
        }.andExpect { status { isCreated() } }
        val id = createReserve(gildo, "Reserva", null, "PERSONAL")
        contribute(gildo, id, 750000, "2026-12-01")
        mvc.get("/v1/goals/$id") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.goal.monthlyEssentialCents") { value(300000) }
            jsonPath("$.goal.targetCents") { value(1800000) }
            jsonPath("$.goal.coverageMonthsHundredths") { value(250) }
        }
    }

    @Test
    fun `meta comum nao aceita alvo zerado nem ficar com saldo negativo ao remover aporte`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        mvc.put("/v1/goals/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Viagem","emergencyReserve":true}"""
        }.andExpect { status { isBadRequest() } }
        val body = contribute(gildo, id, 30000, "2026-12-01").andReturn().response.contentAsString
        val contributionId = json.readTree(body)["contributions"][0]["id"].asString()
        withdraw(gildo, id, 10000, "2026-12-02", null)
        mvc.delete("/v1/goals/$id/contributions/$contributionId") { with(asUser(gildo)) }
            .andExpect { status { isConflict() } }
    }

    @Test
    fun `ajustar ao saldo real para mais lanca receita Rendimento e guarda o mesmo valor, sem mudar o saldo do mes`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-01")
        val before = balance("2026-12")

        adjust(gildo, id, 101500, "2026-12-10").andExpect {
            status { isCreated() }
            jsonPath("$.goal.savedCents") { value(101500) }
            jsonPath("$.contributions[0].kind") { value("YIELD") }
            jsonPath("$.contributions[0].amountCents") { value(1500) }
            jsonPath("$.contributions[1].kind") { value("DEPOSIT") }
        }

        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(1500) }
            jsonPath("$.transfersCents") { value(101500) }
            jsonPath("$.availableBalanceCents") { value(before) }
        }
        mvc.get("/v1/incomes?month=2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$[0].description") { value("Rendimento da reserva") }
        }
    }

    @Test
    fun `ajustar ao saldo real para menos so reduz a reserva e nao mexe no saldo do mes`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-01")
        val before = balance("2026-12")

        adjust(gildo, id, 99000, "2026-12-10").andExpect {
            status { isCreated() }
            jsonPath("$.goal.savedCents") { value(99000) }
            jsonPath("$.contributions[0].kind") { value("YIELD") }
            jsonPath("$.contributions[0].amountCents") { value(-1000) }
        }

        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.transfersCents") { value(100000) }
            jsonPath("$.availableBalanceCents") { value(before) }
        }
    }

    @Test
    fun `ajuste com o mesmo saldo nao cria movimentacao, e so a reserva aceita ajuste`() {
        val reserve = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, reserve, 100000, "2026-12-01")
        adjust(gildo, reserve, 100000, "2026-12-10").andExpect {
            status { isCreated() }
            jsonPath("$.contributions.length()") { value(1) }
        }

        val common = createGoal(gildo, "Viagem", 100000, null)
        adjust(gildo, common, 5000, "2026-12-10").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("GOAL_NOT_RESERVE") }
        }
        adjust(gildo, reserve, -1, "2026-12-10").andExpect { status { isBadRequest() } }
    }

    @Test
    fun `ajuste rejeita data futura ou anterior a ultima movimentacao`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-05")
        adjust(gildo, id, 101500, "2026-12-01").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("GOAL_ADJUSTMENT_DATE_INVALID") }
        }
        adjust(gildo, id, 101500, LocalDate.now(UserTimeZone.zone).plusDays(1).toString()).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("GOAL_ADJUSTMENT_DATE_INVALID") }
        }
    }

    @Test
    fun `receita ligada ao rendimento da reserva nao pode ser apagada direto`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-01")
        adjust(gildo, id, 101500, "2026-12-10")
        val incomeId = json.readTree(
            mvc.get("/v1/incomes?month=2026-12") { with(asUser(gildo)) }.andReturn().response.contentAsString,
        )[0]["id"].asString()
        mvc.delete("/v1/incomes/$incomeId") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("INCOME_LINKED_TO_GOAL") }
        }
    }

    @Test
    fun `job mensal lanca o rendimento do mes anterior uma unica vez e sem mudar o saldo`() {
        val previous = YearMonth.now(UserTimeZone.zone).minusMonths(1)
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        val deposit = previous.atDay(1)
        contribute(gildo, id, 100000, deposit.toString())
        insertRates(deposit.minusDays(5), previous.atEndOfMonth())
        val before = balance(previous.toString())

        val first = runJob(previous.toString()).andReturn().response
        org.junit.jupiter.api.Assertions.assertEquals(200, first.status, first.contentAsString)
        org.junit.jupiter.api.Assertions.assertTrue(first.contentAsString.contains("\"posted\":1"), first.contentAsString)
        runJob(previous.toString()).andExpect { jsonPath("$.posted") { value(0) } }

        mvc.get("/v1/goals/$id") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.contributions[0].kind") { value("YIELD") }
            jsonPath("$.contributions[0].automatic") { value(true) }
            jsonPath("$.contributions[0].date") { value(previous.atEndOfMonth().toString()) }
            jsonPath("$.contributions.length()") { value(2) }
        }
        org.junit.jupiter.api.Assertions.assertEquals(before, balance(previous.toString()))
        val automaticId = json.readTree(
            mvc.get("/v1/goals/$id") { with(asUser(gildo)) }.andReturn().response.contentAsString,
        )["contributions"][0]["id"].asString()
        mvc.delete("/v1/goals/$id/contributions/$automaticId") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("GOAL_CONTRIBUTION_AUTOMATIC") }
        }
        mvc.get("/v1/incomes?month=$previous") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
        }
    }

    @Test
    fun `job espera o CDI do fim do mes e rejeita token errado ou mes atual`() {
        val previous = YearMonth.now(UserTimeZone.zone).minusMonths(1)
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, previous.atDay(1).toString())
        insertRates(previous.atDay(1).minusDays(5), previous.atDay(10))

        runJob(previous.toString()).andExpect {
            jsonPath("$.posted") { value(0) }
            jsonPath("$.waitingForCdi") { value(1) }
        }
        mvc.post("/internal/jobs/reserve-yield?month=$previous") { header("Authorization", "Bearer errado") }
            .andExpect { status { isUnauthorized() } }
        runJob(YearMonth.now(UserTimeZone.zone).toString()).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `remover o rendimento ajustado apaga a receita ligada`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-01")
        val body = adjust(gildo, id, 101500, "2026-12-10").andReturn().response.contentAsString
        val yieldId = json.readTree(body)["contributions"][0]["id"].asString()

        mvc.delete("/v1/goals/$id/contributions/$yieldId") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.savedCents") { value(100000) }
        }
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect { jsonPath("$.incomeCents") { value(0) } }
    }

    @Test
    fun `marcar um deposito como rendimento so troca a etiqueta`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        val body = contribute(gildo, id, 29472, "2026-12-26").andReturn().response.contentAsString
        val contributionId = json.readTree(body)["contributions"][0]["id"].asString()
        val before = balance("2026-12")

        setKind(gildo, id, contributionId, "YIELD").andExpect {
            status { isOk() }
            jsonPath("$.contributions[0].kind") { value("YIELD") }
            jsonPath("$.goal.savedCents") { value(29472) }
        }
        setKind(gildo, id, contributionId, "WITHDRAWAL").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("GOAL_CONTRIBUTION_KIND_INVALID") }
        }
        setKind(gildo, id, contributionId, "DEPOSIT").andExpect { jsonPath("$.contributions[0].kind") { value("DEPOSIT") } }
        org.junit.jupiter.api.Assertions.assertEquals(before, balance("2026-12"))
    }

    @Test
    fun `retiradas e depositos trazem o tipo da movimentacao`() {
        val id = createGoal(gildo, "Viagem", 100000, null)
        contribute(gildo, id, 30000, "2026-12-05")
        withdraw(gildo, id, 10000, "2026-12-10", null).andExpect {
            jsonPath("$.contributions[0].kind") { value("WITHDRAWAL") }
            jsonPath("$.contributions[1].kind") { value("DEPOSIT") }
        }
    }

    @Test
    fun `reserva traz a estimativa do rendimento com as taxas do CDI e respeita o percentual`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        val deposit = LocalDate.now().minusDays(40)
        contribute(gildo, id, 100000, deposit.toString())
        jdbc.update(
            "insert into cdi_rates (rate_date, daily_rate) select d::date, 0.0005 from generate_series(?::date, ?::date, interval '1 day') d",
            deposit.minusDays(5), LocalDate.now(),
        )

        val estimate = mvc.get("/v1/goals/$id") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.goal.cdiPercent") { value(100) }
            jsonPath("$.goal.yieldEstimate.cdiPercent") { value(100) }
            jsonPath("$.goal.yieldEstimate.sinceDate") { value(deposit.toString()) }
        }.andReturn().response.contentAsString
        val net = json.readTree(estimate)["goal"]["yieldEstimate"]["netCents"].asLong()
        org.junit.jupiter.api.Assertions.assertTrue(net > 0)

        mvc.put("/v1/goals/$id") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Reserva","targetCents":600000,"cdiPercent":50}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.goal.cdiPercent") { value(50) }
            jsonPath("$.goal.yieldEstimate.cdiPercent") { value(50) }
        }
        mvc.get("/v1/goals") { with(asUser(gildo)) }.andExpect {
            jsonPath("$[0].yieldEstimate.netCents") { exists() }
        }
    }

    @Test
    fun `sem taxas do CDI a reserva continua funcionando, sem estimativa`() {
        val id = createReserve(gildo, "Reserva", 600000, "PERSONAL")
        contribute(gildo, id, 100000, "2026-12-01")
        mvc.get("/v1/goals/$id") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.goal.yieldEstimate") { doesNotExist() }
        }
        val common = createGoal(gildo, "Viagem", 100000, null)
        mvc.get("/v1/goals/$common") { with(asUser(gildo)) }.andExpect { jsonPath("$.goal.cdiPercent") { doesNotExist() } }
    }

    private fun runJob(month: String): ResultActionsDsl =
        mvc.post("/internal/jobs/reserve-yield?month=$month") { header("Authorization", "Bearer token-de-teste") }

    private fun insertRates(from: LocalDate, to: LocalDate) {
        jdbc.update(
            "insert into cdi_rates (rate_date, daily_rate) select d::date, 0.0005 from generate_series(?::date, ?::date, interval '1 day') d",
            from, to,
        )
    }

    private fun balance(month: String): Long {
        val body = mvc.get("/v1/summaries/$month") { with(asUser(gildo)) }.andReturn().response.contentAsString
        return json.readTree(body)["availableBalanceCents"].asLong()
    }

    private fun adjust(user: UUID, goal: UUID, balanceCents: Long, date: String): ResultActionsDsl =
        mvc.post("/v1/goals/$goal/yield-adjustments") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"balanceCents":$balanceCents,"date":"$date"}"""
        }

    private fun setKind(user: UUID, goal: UUID, contributionId: String, kind: String): ResultActionsDsl =
        mvc.put("/v1/goals/$goal/contributions/$contributionId/kind") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"kind":"$kind"}"""
        }

    private fun postReserve(user: UUID, name: String, targetCents: Long?, profile: String): ResultActionsDsl =
        mvc.post("/v1/goals?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","targetCents":${targetCents ?: "null"},"emergencyReserve":true}"""
        }

    private fun createReserve(user: UUID, name: String, targetCents: Long?, profile: String): UUID {
        val body = postReserve(user, name, targetCents, profile).andExpect { status { isCreated() } }
            .andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["goal"]["id"].asString())
    }

    private fun withdraw(user: UUID, goal: UUID, amountCents: Long, date: String, note: String?): ResultActionsDsl =
        mvc.post("/v1/goals/$goal/withdrawals") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents":$amountCents,"date":"$date","note":${note?.let { "\"$it\"" } ?: "null"}}"""
        }

    private fun createGoal(user: UUID, name: String, targetCents: Long, deadline: String?, profile: String = "PERSONAL"): UUID {
        val deadlineJson = deadline?.let { "\"$it\"" } ?: "null"
        val body = mvc.post("/v1/goals?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","targetCents":$targetCents,"deadline":$deadlineJson}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["goal"]["id"].asString())
    }

    private fun contribute(user: UUID, goal: UUID, amountCents: Long, date: String, profile: String = "PERSONAL"): ResultActionsDsl =
        mvc.post("/v1/goals/$goal/contributions?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"amountCents":$amountCents,"date":"$date"}"""
        }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }
}
