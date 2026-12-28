package app.spendly.api.expense

import app.spendly.api.TestcontainersConfig
import jakarta.persistence.EntityManagerFactory
import java.util.UUID
import org.hibernate.SessionFactory
import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.contains
import org.hamcrest.Matchers.empty
import org.hamcrest.Matchers.hasItems
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForObject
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
@Import(TestcontainersConfig::class)
class ExpenseTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val entityManagerFactory: EntityManagerFactory,
) {
    private lateinit var gildo: UUID
    private lateinit var other: UUID

    @BeforeEach
    fun setUp() {
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from users")
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @Test
    fun `registra despesa com o usuario logado como responsavel`() {
        val alimentacao = categoryOf(gildo, "Alimentação")

        create(gildo, expense(alimentacao, description = "  Mercado  ", amountCents = 25990)).andExpect {
            status { isCreated() }
            jsonPath("$.description") { value("Mercado") }
            jsonPath("$.amountCents") { value(25990) }
            jsonPath("$.category.id") { value(alimentacao.toString()) }
            jsonPath("$.category.name") { value("Alimentação") }
            jsonPath("$.paymentMethod") { value("PIX") }
            jsonPath("$.date") { value("2026-12-10") }
            jsonPath("$.installmentCount") { value(1) }
            jsonPath("$.registeredBy.id") { value(gildo.toString()) }
            jsonPath("$.registeredBy.name") { value("Gildo") }
        }

        assertThat(jdbc.queryForObject<Long>("select amount_cents from expenses")).isEqualTo(25990)
    }

    @Test
    fun `pix debito e dinheiro de hoje ou antes entram pagos, futuro e credito ficam pendentes`() {
        val alimentacao = categoryOf(gildo, "Alimentação")
        val today = java.time.LocalDate.now(app.spendly.api.config.UserTimeZone.zone)

        create(gildo, expense(alimentacao, description = "Pix hoje", date = today.toString())).andExpect { status { isCreated() } }
        create(gildo, expense(alimentacao, description = "Debito", paymentMethod = "DEBIT", date = "2026-01-10")).andExpect { status { isCreated() } }
        create(gildo, expense(alimentacao, description = "Pix futuro", date = today.plusDays(5).toString())).andExpect { status { isCreated() } }
        create(gildo, expense(alimentacao, description = "Credito", paymentMethod = "CREDIT", date = today.toString())).andExpect { status { isCreated() } }
        create(gildo, expense(alimentacao, description = "Pix pendente", date = today.toString(), paid = false)).andExpect { status { isCreated() } }

        assertThat(paidOf("Pix hoje")).isTrue()
        assertThat(paidOf("Debito")).isTrue()
        assertThat(paidOf("Pix futuro")).isFalse()
        assertThat(paidOf("Credito")).isFalse()
        assertThat(paidOf("Pix pendente")).isFalse()
    }

    @Test
    fun `pix lancado ja pago pode ter o valor corrigido sem perder o pagamento`() {
        val lazer = categoryOf(gildo, "Lazer")
        val id = create(gildo, expense(lazer, date = "2026-12-10")).id()
        assertThat(paidOf("Cinema")).isTrue()

        update(gildo, id, expense(lazer, amountCents = 7000, date = "2026-12-10")).andExpect {
            status { isOk() }
            jsonPath("$.installments[0].paid") { value(true) }
            jsonPath("$.installments[0].amountCents") { value(7000) }
        }

        update(gildo, id, expense(lazer, amountCents = 7000, date = "2099-01-10")).andExpect {
            status { isOk() }
            jsonPath("$.installments[0].paid") { value(false) }
        }
    }

    @Test
    fun `pago explicito no credito e recusado`() {
        val alimentacao = categoryOf(gildo, "Alimentação")

        create(gildo, expense(alimentacao, paymentMethod = "CREDIT", paid = true)).andExpect { status { isBadRequest() } }
    }

    private fun paidOf(description: String): Boolean = jdbc.queryForObject<Boolean>(
        "select bool_and(i.paid_at is not null) from expense_installments i join expenses e on e.id = i.expense_id where e.description = ?",
        description,
    )!!

    @Test
    fun `guarda a observacao, mantem se ausente, limpa ao enviar vazia e recusa mais de 500 caracteres`() {
        val alimentacao = categoryOf(gildo, "Alimentação")

        val id = create(gildo, expense(alimentacao, note = "  Plano anual  ")).andExpect {
            status { isCreated() }
            jsonPath("$.note") { value("Plano anual") }
        }.id()

        update(gildo, id, expense(alimentacao, note = "Outra")).andExpect { status { isOk() } }
        update(gildo, id, expense(alimentacao, description = "Cinema 2")).andExpect {
            status { isOk() }
            jsonPath("$.note") { value("Outra") }
        }
        update(gildo, id, expense(alimentacao, note = "")).andExpect {
            status { isOk() }
            jsonPath("$.note") { doesNotExist() }
        }
        create(gildo, expense(alimentacao, note = "a".repeat(501))).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `guarda compra parcelada e despesa compartilhada`() {
        create(
            gildo,
            expense(
                categoryOf(gildo, "Compras pessoais"),
                amountCents = 60000,
                paymentMethod = "CREDIT",
                installmentCount = 6,
            ),
        ).andExpect {
            status { isCreated() }
            jsonPath("$.amountCents") { value(60000) }
            jsonPath("$.installmentCount") { value(6) }
        }
    }

    @Test
    fun `lista as despesas do mes da mais recente para a mais antiga`() {
        val moradia = categoryOf(gildo, "Moradia")
        create(gildo, expense(moradia, description = "Aluguel", date = "2026-12-05"))
        create(gildo, expense(moradia, description = "Luz", date = "2026-12-20"))
        create(gildo, expense(moradia, description = "Novembro", date = "2026-11-30"))
        create(gildo, expense(moradia, description = "Janeiro", date = "2027-01-01"))
        create(other, expense(categoryOf(other, "Moradia"), description = "Da outra", date = "2026-12-10"))

        list(gildo, "month=2026-12").andExpect {
            status { isOk() }
            jsonPath("$[*].expense.description") { value(contains("Luz", "Aluguel")) }
        }
    }

    @Test
    fun `filtra por categoria e forma de pagamento`() {
        val moradia = categoryOf(gildo, "Moradia")
        val lazer = categoryOf(gildo, "Lazer")
        create(gildo, expense(moradia, description = "Aluguel", paymentMethod = "PIX"))
        create(gildo, expense(lazer, description = "Cinema", paymentMethod = "CREDIT"))
        create(gildo, expense(lazer, description = "Show", paymentMethod = "PIX"))

        list(gildo, "month=2026-12&categoryId=$lazer").andExpect {
            jsonPath("$[*].expense.description") { value(hasItems("Cinema", "Show")) }
            jsonPath("$.length()") { value(2) }
        }
        list(gildo, "month=2026-12&categoryId=$lazer&paymentMethod=PIX").andExpect {
            jsonPath("$[*].expense.description") { value(contains("Show")) }
        }
    }

    @Test
    fun `mes e obrigatorio e validado`() {
        list(gildo, "").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[0].field") { value("month") }
        }
        list(gildo, "month=2026-13").andExpect { status { isBadRequest() } }
        list(gildo, "month=2026-12&paymentMethod=BOLETO").andExpect {
            status { isBadRequest() }
            jsonPath("$.errors[0].field") { value("paymentMethod") }
        }
    }

    @Test
    fun `altera e exclui despesa`() {
        val id = create(gildo, expense(categoryOf(gildo, "Lazer"))).id()
        val restaurantes = categoryOf(gildo, "Restaurantes")

        update(gildo, id, expense(restaurantes, description = "Jantar", amountCents = 15000, paymentMethod = "DEBIT"))
            .andExpect {
                status { isOk() }
                jsonPath("$.description") { value("Jantar") }
                jsonPath("$.amountCents") { value(15000) }
                jsonPath("$.category.name") { value("Restaurantes") }
                jsonPath("$.paymentMethod") { value("DEBIT") }
            }
        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { jsonPath("$.description") { value("Jantar") } }

        mvc.delete("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `categoria precisa ser do usuario e estar ativa`() {
        create(gildo, expense(categoryOf(other, "Moradia"))).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }
        create(gildo, expense(UUID.randomUUID())).andExpect { jsonPath("$.code") { value("INVALID_CATEGORY") } }

        val lazer = categoryOf(gildo, "Lazer")
        mvc.post("/v1/categories/$lazer/archive") { with(asUser(gildo)) }
        create(gildo, expense(lazer)).andExpect { jsonPath("$.code") { value("INVALID_CATEGORY") } }
    }

    @Test
    fun `despesa pode manter categoria arquivada depois do registro, mas nao trocar para outra arquivada`() {
        val lazer = categoryOf(gildo, "Lazer")
        val viagens = categoryOf(gildo, "Viagens")
        val id = create(gildo, expense(lazer)).id()
        mvc.post("/v1/categories/$lazer/archive") { with(asUser(gildo)) }
        mvc.post("/v1/categories/$viagens/archive") { with(asUser(gildo)) }

        update(gildo, id, expense(lazer, description = "Cinema e pipoca")).andExpect {
            status { isOk() }
            jsonPath("$.category.archived") { value(true) }
        }
        update(gildo, id, expense(viagens)).andExpect { jsonPath("$.code") { value("INVALID_CATEGORY") } }
    }

    @Test
    fun `usuario nao enxerga nem altera despesa de outro`() {
        val id = create(other, expense(categoryOf(other, "Lazer"))).id()

        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect {
            status { isNotFound() }
            jsonPath("$.code") { value("NOT_FOUND") }
        }
        update(gildo, id, expense(categoryOf(gildo, "Lazer"))).andExpect { status { isNotFound() } }
        mvc.delete("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        assertThat(jdbc.queryForObject<Int>("select count(*) from expenses where id = ?", id)).isOne()
    }

    @Test
    fun `valida os campos da despesa`() {
        create(
            gildo,
            """
            {"description":" ","amountCents":0,"categoryId":"${categoryOf(gildo, "Lazer")}",
             "paymentMethod":"PIX","date":"2026-12-10","installmentCount":61}
            """,
        ).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[*].field") { value(hasItems("description", "amountCents", "installmentCount")) }
        }
        create(gildo, expense(categoryOf(gildo, "Lazer"), paymentMethod = "BOLETO")).andExpect {
            status { isBadRequest() }
        }
    }

    @Test
    fun `cada parcela nova custa um unico insert, sem select antes`() {
        val statistics = entityManagerFactory.unwrap(SessionFactory::class.java).statistics.apply { isStatisticsEnabled = true }
        val category = categoryOf(gildo, "Compras pessoais")
        fun statementsToCreate(installments: Int): Long {
            statistics.clear()
            create(gildo, expense(category, amountCents = 120000, installmentCount = installments, paid = false)).andExpect { status { isCreated() } }
            return statistics.prepareStatementCount
        }

        val single = statementsToCreate(1)
        val twelve = statementsToCreate(12)

        assertThat(twelve - single).isEqualTo(11)
    }

    @Test
    fun `compra parcelada gera parcelas com valor e mes de vencimento`() {
        val id = create(
            gildo,
            expense(categoryOf(gildo, "Compras pessoais"), amountCents = 10000, date = "2026-12-15", installmentCount = 3),
        ).andExpect {
            jsonPath("$.installments[*].amountCents") { value(contains(3334, 3333, 3333)) }
            jsonPath("$.installments[*].dueDate") { value(contains("2026-12-15", "2027-01-15", "2027-02-15")) }
            jsonPath("$.installments[*].paid") { value(contains(false, false, false)) }
        }.id()

        list(gildo, "month=2027-01").andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].expense.id") { value(id.toString()) }
            jsonPath("$[0].expense.amountCents") { value(10000) }
            jsonPath("$[0].installment.number") { value(2) }
            jsonPath("$[0].installment.amountCents") { value(3333) }
        }
        list(gildo, "month=2027-03").andExpect { jsonPath("$") { value(empty<Any>()) } }
        assertThat(jdbc.queryForObject<Long>("select sum(amount_cents) from expense_installments where expense_id = ?", id))
            .isEqualTo(10000)
    }

    @Test
    fun `compra em andamento lanca so da parcela atual em diante, mantendo a numeracao`() {
        val id = create(
            gildo,
            expense(
                categoryOf(gildo, "Compras pessoais"),
                amountCents = 12000,
                date = "2026-12-15",
                installmentCount = 6,
                firstInstallmentNumber = 4,
            ),
        ).andExpect {
            jsonPath("$.firstInstallmentNumber") { value(4) }
            jsonPath("$.installments[*].number") { value(contains(4, 5, 6)) }
            jsonPath("$.installments[*].amountCents") { value(contains(2000, 2000, 2000)) }
            jsonPath("$.installments[*].dueDate") { value(contains("2026-12-15", "2027-01-15", "2027-02-15")) }
        }.id()

        list(gildo, "month=2027-01").andExpect { jsonPath("$[0].installment.number") { value(5) } }
        list(gildo, "month=2026-11").andExpect { jsonPath("$") { value(empty<Any>()) } }

        update(
            gildo,
            id,
            expense(
                categoryOf(gildo, "Compras pessoais"),
                amountCents = 12000,
                date = "2026-12-15",
                installmentCount = 6,
                firstInstallmentNumber = 5,
            ),
        ).andExpect { jsonPath("$.installments[*].number") { value(contains(5, 6)) } }
    }

    @Test
    fun `parcela atual maior que o total de parcelas responde INVALID_INSTALLMENTS`() {
        create(gildo, expense(categoryOf(gildo, "Lazer"), installmentCount = 3, firstInstallmentNumber = 4)).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_INSTALLMENTS") }
        }
    }

    @Test
    fun `parcela atual igual ao total lanca so a ultima parcela`() {
        create(
            gildo,
            expense(categoryOf(gildo, "Lazer"), amountCents = 9000, installmentCount = 3, firstInstallmentNumber = 3),
        ).andExpect {
            jsonPath("$.installments.length()") { value(1) }
            jsonPath("$.installments[0].number") { value(3) }
        }
    }

    @Test
    fun `parcela atual nao muda depois de parcela paga`() {
        val lazer = categoryOf(gildo, "Lazer")
        val id = create(gildo, expense(lazer, amountCents = 9000, installmentCount = 3, firstInstallmentNumber = 2)).id()
        installment(gildo, id, 2, "pay").andExpect { status { isOk() } }
        update(gildo, id, expense(lazer, amountCents = 9000, installmentCount = 3, firstInstallmentNumber = 3)).andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EXPENSE_HAS_PAID_INSTALLMENTS") }
        }
    }

    @Test
    fun `valor da parcela acima do limite no total responde VALIDATION_FAILED`() {
        create(
            gildo,
            expense(
                categoryOf(gildo, "Lazer"),
                amountCents = 100_000_000_000,
                installmentCount = 2,
                amountType = "INSTALLMENT",
            ),
        ).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
        }
    }

    @Test
    fun `valor informado como da parcela vira total multiplicado pelo numero de parcelas`() {
        create(
            gildo,
            expense(categoryOf(gildo, "Lazer"), amountCents = 3333, installmentCount = 3, amountType = "INSTALLMENT"),
        ).andExpect {
            jsonPath("$.amountCents") { value(9999) }
            jsonPath("$.installments[*].amountCents") { value(contains(3333, 3333, 3333)) }
        }
    }

    @Test
    fun `valor da parcela com compra em andamento guarda o total da compra inteira`() {
        create(
            gildo,
            expense(
                categoryOf(gildo, "Lazer"),
                amountCents = 1000,
                installmentCount = 10,
                firstInstallmentNumber = 8,
                amountType = "INSTALLMENT",
            ),
        ).andExpect {
            jsonPath("$.amountCents") { value(10000) }
            jsonPath("$.installments[*].number") { value(contains(8, 9, 10)) }
            jsonPath("$.installments[*].amountCents") { value(contains(1000, 1000, 1000)) }
        }
    }

    @Test
    fun `total por categoria soma a parcela do mes, nao a compra inteira`() {
        create(
            gildo,
            expense(categoryOf(gildo, "Compras pessoais"), amountCents = 60000, date = "2026-12-10", installmentCount = 6),
        )

        mvc.get("/v1/categories/spending?month=2027-02") { with(asUser(gildo)) }.andExpect {
            jsonPath("$[0].category.name") { value("Compras pessoais") }
            jsonPath("$[0].totalCents") { value(10000) }
        }
    }

    @Test
    fun `alterar valor ou parcelas refaz as parcelas`() {
        val id = create(gildo, expense(categoryOf(gildo, "Lazer"), amountCents = 10000, installmentCount = 3)).id()

        update(gildo, id, expense(categoryOf(gildo, "Lazer"), amountCents = 10000, installmentCount = 2, date = "2027-01-31"))
            .andExpect {
                status { isOk() }
                jsonPath("$.installments[*].amountCents") { value(contains(5000, 5000)) }
                jsonPath("$.installments[*].dueDate") { value(contains("2027-01-31", "2027-02-28")) }
            }
        assertThat(jdbc.queryForObject<Int>("select count(*) from expense_installments where expense_id = ?", id))
            .isEqualTo(2)
    }

    @Test
    fun `mudar a data leva a parcela para o novo mes, com os filtros valendo nos meses seguintes`() {
        val moradia = categoryOf(gildo, "Moradia")
        val id = create(gildo, expense(moradia, amountCents = 20000, date = "2026-12-10", installmentCount = 2))
            .id()

        list(gildo, "month=2027-01&categoryId=$moradia").andExpect {
            jsonPath("$[0].installment.number") { value(2) }
        }

        update(gildo, id, expense(moradia, amountCents = 20000, date = "2027-02-10", installmentCount = 2))
        list(gildo, "month=2026-12").andExpect { jsonPath("$") { value(empty<Any>()) } }
        list(gildo, "month=2027-03").andExpect { jsonPath("$[0].installment.number") { value(2) } }
        mvc.get("/v1/categories/spending?month=2027-02") { with(asUser(gildo)) }
            .andExpect { jsonPath("$[0].totalCents") { value(10000) } }
    }

    @Test
    fun `parcela paga preserva o historico da compra`() {
        val lazer = categoryOf(gildo, "Lazer")
        val id = create(gildo, expense(lazer, amountCents = 30000, installmentCount = 3)).id()

        installment(gildo, id, 1, "pay").andExpect {
            status { isOk() }
            jsonPath("$.installments[*].paid") { value(contains(true, false, false)) }
        }
        update(gildo, id, expense(lazer, amountCents = 45000, installmentCount = 3)).andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EXPENSE_HAS_PAID_INSTALLMENTS") }
        }
        mvc.delete("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EXPENSE_HAS_PAID_INSTALLMENTS") }
        }
        update(gildo, id, expense(lazer, description = "Show", amountCents = 30000, installmentCount = 3)).andExpect {
            status { isOk() }
            jsonPath("$.description") { value("Show") }
            jsonPath("$.installments[*].paid") { value(contains(true, false, false)) }
        }

        installment(gildo, id, 1, "unpay").andExpect { jsonPath("$.installments[0].paid") { value(false) } }
        mvc.delete("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        assertThat(jdbc.queryForObject<Int>("select count(*) from expense_installments where expense_id = ?", id)).isZero()
    }

    @Test
    fun `parcela inexistente ou de outro usuario responde NOT_FOUND`() {
        val minha = create(gildo, expense(categoryOf(gildo, "Lazer"), installmentCount = 2)).id()
        val daOutra = create(other, expense(categoryOf(other, "Lazer"), installmentCount = 2)).id()

        installment(gildo, minha, 3, "pay").andExpect { status { isNotFound() } }
        installment(gildo, daOutra, 1, "pay").andExpect { status { isNotFound() } }
        assertThat(jdbc.queryForObject<Int>("select count(*) from expense_installments where paid_at is not null"))
            .isZero()
    }

    @Test
    fun `valor menor que um centavo por parcela responde INVALID_INSTALLMENTS`() {
        create(gildo, expense(categoryOf(gildo, "Lazer"), amountCents = 2, installmentCount = 3)).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_INSTALLMENTS") }
        }
    }

    @Test
    fun `tarefas do dia trazem o que vence na data ou foi comprado nela, sem olhar o dia do registro`() {
        val casa = categoryOf(gildo, "Moradia")
        create(gildo, expense(casa, description = "Mercado", date = "2026-12-10"))
        create(gildo, expense(casa, description = "Luz", date = "2026-11-30"))
        create(gildo, expense(casa, description = "Farmácia", date = "2026-12-11"))
        create(
            gildo,
            expense(casa, description = "Geladeira", amountCents = 60000, date = "2026-09-10", installmentCount = 6),
        )
        create(
            gildo,
            expense(casa, description = "Sofá", amountCents = 30000, date = "2026-08-05", installmentCount = 3),
        )
        create(other, expense(categoryOf(other, "Moradia"), description = "Da outra", date = "2026-12-10"))

        daily(gildo, "2026-12-10").andExpect {
            status { isOk() }
            jsonPath("$[*].expense.description") { value(contains("Mercado", "Geladeira")) }
            jsonPath("$.length()") { value(2) }
            jsonPath("$[1].installment.number") { value(4) }
            jsonPath("$[1].installment.dueDate") { value("2026-12-10") }
        }
    }

    @Test
    fun `tarefas do dia exigem a data`() {
        mvc.get("/v1/expenses/daily") { with(asUser(gildo)) }.andExpect {
            status { isBadRequest() }
            jsonPath("$.errors[0].field") { value("date") }
        }
        daily(gildo, "2026-12-01").andExpect { jsonPath("$") { value(empty<Any>()) } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/expenses?month=2026-12").andExpect { status { isUnauthorized() } }
        mvc.get("/v1/expenses/daily?date=2026-12-10").andExpect { status { isUnauthorized() } }
    }

    private fun expense(
        categoryId: UUID,
        description: String = "Cinema",
        amountCents: Long = 5000,
        paymentMethod: String = "PIX",
        date: String = "2026-12-10",
        installmentCount: Int = 1,
        firstInstallmentNumber: Int? = null,
        amountType: String? = null,
        note: String? = null,
        paid: Boolean? = null,
    ) = """
        {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
         "paymentMethod":"$paymentMethod","date":"$date","installmentCount":$installmentCount
         ${firstInstallmentNumber?.let { ""","firstInstallmentNumber":$it""" } ?: ""}
         ${amountType?.let { ""","amountType":"$it"""" } ?: ""}
         ${note?.let { ""","note":"$it"""" } ?: ""}
         ${paid?.let { ""","paid":$it""" } ?: ""}}
    """

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }

    private fun list(user: UUID, query: String): ResultActionsDsl =
        mvc.get("/v1/expenses?$query") { with(asUser(user)) }

    private fun daily(user: UUID, date: String): ResultActionsDsl =
        mvc.get("/v1/expenses/daily?date=$date") { with(asUser(user)) }

    private fun create(user: UUID, body: String): ResultActionsDsl =
        mvc.post("/v1/expenses") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun update(user: UUID, id: UUID, body: String): ResultActionsDsl =
        mvc.put("/v1/expenses/$id") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun installment(user: UUID, id: UUID, number: Int, action: String): ResultActionsDsl =
        mvc.post("/v1/expenses/$id/installments/$number/$action") { with(asUser(user)) }

    private fun categoryOf(user: UUID, name: String): UUID =
        checkNotNull(jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = ?", user, name))

    private fun ResultActionsDsl.id(): UUID =
        UUID.fromString(json.readTree(andReturn().response.contentAsString)["id"].asString())
}
