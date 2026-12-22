package app.spendly.api.sharedaccount

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.hamcrest.Matchers.hasItem
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import
import org.springframework.http.MediaType
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.jdbc.core.queryForList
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
class CoupleProfileTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID
    private lateinit var parceira: UUID
    private lateinit var intrusa: UUID
    private lateinit var accountId: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        parceira = register("Parceira", "parceira@example.com")
        intrusa = register("Intrusa", "intrusa@example.com")
        accountId = UUID.fromString(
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
    }

    @AfterEach
    fun clean() {
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from cards")
        jdbc.update("delete from incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from categories")
        jdbc.update("delete from shared_account_invitations")
        jdbc.update("delete from shared_account_members")
        jdbc.update("delete from shared_accounts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from users")
    }

    @Test
    fun `quando a ultima pessoa sai, a conta e os registros do casal sao apagados e os pessoais ficam`() {
        val couple = categoryOf(gildo, "COUPLE", "Moradia")
        expense(gildo, "COUPLE", couple, "Aluguel", 150000).andExpect { status { isCreated() } }
        income(gildo, "COUPLE", "Salário", 500000).andExpect { status { isCreated() } }
        val personal = categoryOf(gildo, "PERSONAL", "Moradia")
        expense(gildo, "PERSONAL", personal, "Cinema", 5000).andExpect { status { isCreated() } }

        mvc.delete("/v1/shared-account/membership") { with(asUser(parceira)) }.andExpect { status { isNoContent() } }
        check(jdbc.queryForObject<Long>("select count(*) from expenses where shared_account_id is not null")!! == 1L)

        mvc.delete("/v1/shared-account/membership") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        val tables = jdbc.queryForList<String>(
            "select table_name from information_schema.columns " +
                "where table_schema = 'public' and column_name = 'shared_account_id'",
        )
        check(tables.containsAll(listOf("expenses", "incomes", "categories", "goals", "cards", "monthly_plans")))
        tables.forEach {
            check(jdbc.queryForObject<Long>("select count(*) from $it where shared_account_id is not null")!! == 0L) {
                "sobrou registro do casal em $it"
            }
        }
        check(jdbc.queryForObject<Long>("select count(*) from shared_accounts")!! == 0L)
        check(jdbc.queryForObject<Long>("select count(*) from expenses where description = 'Cinema'")!! == 1L)
    }

    @Test
    fun `profile ausente ou vazio vale pessoal e profile desconhecido e rejeitado`() {
        mvc.get("/v1/categories") { with(asUser(gildo)) }.andExpect { status { isOk() } }
        mvc.get("/v1/categories?profile=") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.length()") { value(13) }
        }
        mvc.get("/v1/categories?profile=XYZ") { with(asUser(gildo)) }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[0].field") { value("profile") }
        }
    }

    @Test
    fun `quem nao participa de uma conta nao acessa o perfil do casal`() {
        mvc.get("/v1/categories?profile=COUPLE") { with(asUser(intrusa)) }.andExpect { status { isForbidden() } }
        mvc.get("/v1/expenses?month=2026-12&profile=COUPLE") { with(asUser(intrusa)) }.andExpect { status { isForbidden() } }
        mvc.get("/v1/summaries/2026-12?profile=COUPLE") { with(asUser(intrusa)) }.andExpect { status { isForbidden() } }
    }

    @Test
    fun `a conta nasce com as categorias iniciais, separadas das pessoais`() {
        mvc.get("/v1/categories?profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            status { isOk() }
            jsonPath("$.length()") { value(13) }
        }
        val personal = categoryOf(gildo, "PERSONAL", "Moradia")
        val couple = categoryOf(gildo, "COUPLE", "Moradia")
        check(personal != couple)

        mvc.get("/v1/categories/$couple") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        mvc.get("/v1/categories/$couple?profile=COUPLE") { with(asUser(parceira)) }.andExpect { status { isOk() } }
    }

    @Test
    fun `categoria do casal aceita nome igual ao de uma pessoal e rejeita repetir no casal`() {
        category(gildo, "COUPLE", "Pets").andExpect { status { isCreated() } }
        category(gildo, "PERSONAL", "Pets").andExpect { status { isCreated() } }
        category(parceira, "COUPLE", "Pets").andExpect { status { isConflict() } }
    }

    @Test
    fun `despesa do casal e vista pelos dois, conta uma vez e nao entra no pessoal`() {
        val moradia = categoryOf(gildo, "COUPLE", "Moradia")
        expense(gildo, "COUPLE", moradia, "Aluguel", 150000).andExpect {
            status { isCreated() }
            jsonPath("$.registeredBy.name") { value("Gildo") }
        }
        expense(parceira, "COUPLE", moradia, "Condomínio", 30000).andExpect {
            jsonPath("$.registeredBy.name") { value("Parceira") }
        }
        expense(gildo, "PERSONAL", categoryOf(gildo, "PERSONAL", "Lazer"), "Cinema", 5000)

        listOf(gildo, parceira).forEach { user ->
            mvc.get("/v1/expenses?month=2026-12&profile=COUPLE") { with(asUser(user)) }.andExpect {
                jsonPath("$.length()") { value(2) }
            }
            mvc.get("/v1/summaries/2026-12?profile=COUPLE") { with(asUser(user)) }.andExpect {
                jsonPath("$.totalCents") { value(180000) }
                jsonPath("$.byRegistrant.length()") { value(2) }
                jsonPath("$.byRegistrant[0].name") { value("Gildo") }
                jsonPath("$.byRegistrant[0].totalCents") { value(150000) }
                jsonPath("$.byRegistrant[0].shareBasisPoints") { value(8333) }
                jsonPath("$.byRegistrant[1].name") { value("Parceira") }
                jsonPath("$.byRegistrant[1].shareBasisPoints") { value(1667) }
            }
        }
        mvc.get("/v1/expenses?month=2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].expense.description") { value("Cinema") }
        }
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect { jsonPath("$.totalCents") { value(5000) } }
        mvc.get("/v1/expenses?month=2026-12") { with(asUser(parceira)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/categories/spending?month=2026-12&profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            jsonPath("$[0].totalCents") { value(180000) }
        }
    }

    @Test
    fun `os dois editam e excluem despesas do casal, mas o pessoal nao enxerga`() {
        val moradia = categoryOf(gildo, "COUPLE", "Moradia")
        val id = json.readTree(expense(gildo, "COUPLE", moradia, "Aluguel", 150000).andReturn().response.contentAsString)["id"].asString()

        mvc.put("/v1/expenses/$id?profile=COUPLE") {
            with(asUser(parceira))
            contentType = MediaType.APPLICATION_JSON
            content = body(moradia, "Aluguel novo", 160000)
        }.andExpect {
            status { isOk() }
            jsonPath("$.amountCents") { value(160000) }
            jsonPath("$.registeredBy.name") { value("Gildo") }
        }
        mvc.get("/v1/expenses/$id") { with(asUser(gildo)) }.andExpect { status { isNotFound() } }
        mvc.delete("/v1/expenses/$id?profile=COUPLE") { with(asUser(parceira)) }.andExpect { status { isNoContent() } }
    }

    @Test
    fun `categoria precisa ser do mesmo perfil da despesa`() {
        expense(gildo, "COUPLE", categoryOf(gildo, "PERSONAL", "Moradia"), "Aluguel", 150000).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }
        expense(gildo, "PERSONAL", categoryOf(gildo, "COUPLE", "Moradia"), "Aluguel", 150000).andExpect {
            status { isBadRequest() }
        }
    }

    @Test
    fun `quem sai perde o casal, mantem o pessoal e os registros ficam com quem permanece`() {
        val moradia = categoryOf(gildo, "COUPLE", "Moradia")
        expense(parceira, "COUPLE", moradia, "Aluguel", 150000)
        expense(parceira, "PERSONAL", categoryOf(parceira, "PERSONAL", "Lazer"), "Cinema", 5000)

        mvc.delete("/v1/shared-account/membership") { with(asUser(parceira)) }.andExpect { status { isNoContent() } }

        mvc.get("/v1/expenses?month=2026-12&profile=COUPLE") { with(asUser(parceira)) }.andExpect { status { isForbidden() } }
        mvc.get("/v1/expenses?month=2026-12") { with(asUser(parceira)) }.andExpect { jsonPath("$.length()") { value(1) } }
        mvc.get("/v1/expenses?month=2026-12&profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].expense.registeredBy.name") { value("Parceira") }
        }
    }

    @Test
    fun `receita do casal e separada da pessoal e vista pelos dois`() {
        income(gildo, "COUPLE", "Salário dela", 400000).andExpect { status { isCreated() } }
        income(gildo, "PERSONAL", "Freela", 50000).andExpect { status { isCreated() } }

        mvc.get("/v1/incomes?month=2026-12&profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].description") { value("Salário dela") }
        }
        mvc.get("/v1/incomes?month=2026-12") { with(asUser(parceira)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/summaries/2026-12?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(400000) }
        }
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect { jsonPath("$.incomeCents") { value(50000) } }
        income(intrusa, "COUPLE", "X", 100).andExpect { status { isForbidden() } }
    }

    @Test
    fun `teto de gastos do casal vem do planejamento e das receitas do casal`() {
        income(gildo, "COUPLE", "Salário dela", 400000).andExpect { status { isCreated() } }
        income(gildo, "PERSONAL", "Freela", 100000).andExpect { status { isCreated() } }
        mvc.put("/v1/plans/2026-12?profile=COUPLE") {
            with(asUser(parceira))
            contentType = MediaType.APPLICATION_JSON
            content = """{"needsBasisPoints": 6000, "wantsBasisPoints": 2500, "savingsBasisPoints": 1500}"""
        }.andExpect { status { isOk() } }

        expense(parceira, "COUPLE", categoryOf(gildo, "COUPLE", "Moradia"), "Aluguel", 70000)

        mvc.get("/v1/summaries/2026-12?profile=COUPLE") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.budget.amountCents") { value(340000) }
            jsonPath("$.budget.balanceCents") { value(270000) }
        }
        mvc.get("/v1/summaries/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.budget.amountCents") { value(80000) }
            jsonPath("$.budget.balanceCents") { value(80000) }
        }
        mvc.get("/v1/plans/2026-12?profile=COUPLE") { with(asUser(intrusa)) }.andExpect { status { isForbidden() } }
    }

    @Test
    fun `planejamento 50-30-20 do casal usa so as despesas e receitas do casal`() {
        income(gildo, "COUPLE", "Salário dela", 1000000).andExpect { status { isCreated() } }
        mvc.put("/v1/plans/2026-12?profile=COUPLE") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{}"""
        }.andExpect { status { isOk() } }
        expense(parceira, "COUPLE", categoryOf(gildo, "COUPLE", "Moradia"), "Aluguel", 150000)
        expense(gildo, "PERSONAL", categoryOf(gildo, "PERSONAL", "Moradia"), "Pessoal", 90000)

        mvc.get("/v1/plans/2026-12?profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            status { isOk() }
            jsonPath("$.incomeCents") { value(1000000) }
            jsonPath("$.groups[0].usedCents") { value(150000) }
        }
        mvc.get("/v1/plans/2026-12") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.incomeCents") { value(0) }
            jsonPath("$.groups[0].usedCents") { value(90000) }
        }
    }

    @Test
    fun `move a despesa do pessoal para o casal usando a categoria de mesmo nome`() {
        val personal = categoryOf(gildo, "PERSONAL", "Moradia")
        val id = expenseId(expense(gildo, "PERSONAL", personal, "Aluguel", 150000))

        mvc.post("/v1/expenses/$id/move") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """{"targetProfile":"COUPLE"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.category.id") { value(categoryOf(gildo, "COUPLE", "Moradia").toString()) }
            jsonPath("$.amountCents") { value(150000) }
        }

        mvc.get("/v1/expenses?month=2026-12") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(0) } }
        mvc.get("/v1/expenses?month=2026-12&profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            jsonPath("$.length()") { value(1) }
            jsonPath("$[0].expense.registeredBy.name") { value("Gildo") }
        }
    }

    @Test
    fun `mover cria no destino a categoria que nao existe la e traz de volta ao pessoal`() {
        category(gildo, "PERSONAL", "Pets").andExpect { status { isCreated() } }
        val id = expenseId(expense(gildo, "PERSONAL", categoryOf(gildo, "PERSONAL", "Pets"), "Ração", 8000))

        move(gildo, "PERSONAL", id, "COUPLE").andExpect { status { isOk() } }
        val created = categoryOf(gildo, "COUPLE", "Pets")
        mvc.get("/v1/expenses/$id?profile=COUPLE") { with(asUser(parceira)) }.andExpect {
            jsonPath("$.category.id") { value(created.toString()) }
        }

        move(gildo, "COUPLE", id, "PERSONAL").andExpect {
            status { isOk() }
            jsonPath("$.category.id") { value(categoryOf(gildo, "PERSONAL", "Pets").toString()) }
        }
        mvc.get("/v1/expenses?month=2026-12") { with(asUser(gildo)) }.andExpect { jsonPath("$.length()") { value(1) } }
    }

    @Test
    fun `so quem registrou tira a despesa do casal, e mover exige perfil diferente e conta`() {
        val couple = categoryOf(gildo, "COUPLE", "Moradia")
        val id = expenseId(expense(gildo, "COUPLE", couple, "Aluguel", 150000))

        move(parceira, "COUPLE", id, "PERSONAL").andExpect { status { isForbidden() } }
        move(gildo, "COUPLE", id, "COUPLE").andExpect { status { isBadRequest() } }
        move(intrusa, "PERSONAL", id, "COUPLE").andExpect { status { isForbidden() } }
        move(gildo, "COUPLE", id, "PERSONAL").andExpect { status { isOk() } }
    }

    @Test
    fun `mover aceita categoria escolhida e recusa a que e do perfil de origem`() {
        val personal = categoryOf(gildo, "PERSONAL", "Moradia")
        val id = expenseId(expense(gildo, "PERSONAL", personal, "Aluguel", 150000))

        move(gildo, "PERSONAL", id, "COUPLE", ""","categoryId":"$personal"""").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }
        val lazer = categoryOf(gildo, "COUPLE", "Lazer")
        move(gildo, "PERSONAL", id, "COUPLE", ""","categoryId":"$lazer"""").andExpect {
            status { isOk() }
            jsonPath("$.category.id") { value(lazer.toString()) }
        }
    }

    @Test
    fun `mover leva o cartao de mesmo nome e sem correspondente deixa a despesa sem cartao`() {
        val coupleCard = card(gildo, "COUPLE", "Nubank", dueDay = 20)
        val personalCard = card(gildo, "PERSONAL", "Nubank", dueDay = 5)
        val lonelyCard = card(gildo, "PERSONAL", "Inter", dueDay = 5)
        val categoryId = categoryOf(gildo, "PERSONAL", "Moradia")

        val withMatch = expenseId(creditExpense(categoryId, personalCard))
        move(gildo, "PERSONAL", withMatch, "COUPLE").andExpect {
            status { isOk() }
            jsonPath("$.card.id") { value(coupleCard.toString()) }
            jsonPath("$.installments[0].dueDate") { value("2027-01-20") }
        }

        val withoutMatch = expenseId(creditExpense(categoryId, lonelyCard))
        move(gildo, "PERSONAL", withoutMatch, "COUPLE").andExpect {
            status { isOk() }
            jsonPath("$.card") { doesNotExist() }
            jsonPath("$.installments[0].dueDate") { value("2026-12-10") }
        }

        val paid = expenseId(creditExpense(categoryId, lonelyCard))
        mvc.post("/v1/expenses/$paid/installments/1/pay") { with(asUser(gildo)) }.andExpect { status { isOk() } }
        move(gildo, "PERSONAL", paid, "COUPLE").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("EXPENSE_HAS_PAID_INSTALLMENTS") }
        }
    }

    private fun card(user: UUID, profile: String, name: String, dueDay: Int): UUID {
        val body = mvc.post("/v1/cards?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","brand":"VISA","color":"#5275D8","closingDay":25,"dueDay":$dueDay}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun creditExpense(categoryId: UUID, cardId: UUID) =
        mvc.post("/v1/expenses") {
            with(asUser(gildo))
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Notebook","amountCents":30000,"categoryId":"$categoryId","paymentMethod":"CREDIT",
                 "date":"2026-12-10","installmentCount":1,"cardId":"$cardId"}
            """
        }

    private fun expenseId(result: ResultActionsDsl): String =
        json.readTree(result.andReturn().response.contentAsString)["id"].asString()

    private fun move(user: UUID, profile: String, id: String, target: String, extra: String = "") =
        mvc.post("/v1/expenses/$id/move?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"targetProfile":"$target"$extra}"""
        }

    private fun income(user: UUID, profile: String, description: String, amountCents: Long) =
        mvc.post("/v1/incomes?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"description":"$description","amountCents":$amountCents,"date":"2026-12-05"}"""
        }

    private fun categoryOf(user: UUID, profile: String, name: String): UUID {
        val body = mvc.get("/v1/categories?profile=$profile") { with(asUser(user)) }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body).first { it["name"].asString() == name }["id"].asString())
    }

    private fun category(user: UUID, profile: String, name: String): ResultActionsDsl =
        mvc.post("/v1/categories?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"$name","color":"#5275D8","icon":"pets","budgetGroup":"WANTS"}"""
        }

    private fun body(categoryId: UUID, description: String, amountCents: Long) = """
        {"description":"$description","amountCents":$amountCents,"categoryId":"$categoryId",
         "paymentMethod":"PIX","date":"2026-12-10","installmentCount":1}
    """

    private fun expense(user: UUID, profile: String, categoryId: UUID, description: String, amountCents: Long) =
        mvc.post("/v1/expenses?profile=$profile") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = body(categoryId, description, amountCents)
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
