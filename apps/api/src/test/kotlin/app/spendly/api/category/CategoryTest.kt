package app.spendly.api.category

import app.spendly.api.TestcontainersConfig
import app.spendly.api.category.service.DEFAULT_CATEGORIES
import java.util.UUID
import org.assertj.core.api.Assertions.assertThat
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
class CategoryTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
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
    fun `cadastro cria as categorias iniciais da spec com a classificacao 50-30-20`() {
        val categories = json.readTree(list(gildo).andExpect { status { isOk() } }.andReturn().response.contentAsString)
            .iterator().asSequence().toList()

        val byName = categories.associate { it["name"].asString() to it["budgetGroup"].asString() }
        assertThat(byName).containsExactlyInAnyOrderEntriesOf(
            DEFAULT_CATEGORIES.associate { it.name to it.budgetGroup.name },
        )
        assertThat(byName).containsEntry("Moradia", "NEEDS")
            .containsEntry("Lazer", "WANTS")
            .containsEntry("Investimentos", "SAVINGS")
            .containsEntry("Outros", "UNCLASSIFIED")
        assertThat(categories.map { it["name"].asString() }.first()).isEqualTo("Alimentação")
    }

    @Test
    fun `cria, consulta e altera uma categoria`() {
        val id = create(gildo, """{"name":" Pets ","color":"#a1b2c3","icon":"pets","budgetGroup":"WANTS"}""")
            .andExpect {
                status { isCreated() }
                jsonPath("$.name") { value("Pets") }
                jsonPath("$.color") { value("#A1B2C3") }
                jsonPath("$.archived") { value(false) }
            }.id()

        mvc.put("/v1/categories/$id") {
            with(jwt().jwt { it.subject(gildo.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Pet","color":"#000000","icon":"cruelty_free","budgetGroup":"NEEDS"}"""
        }.andExpect {
            status { isOk() }
            jsonPath("$.name") { value("Pet") }
            jsonPath("$.budgetGroup") { value("NEEDS") }
        }

        mvc.get("/v1/categories/$id") { with(jwt().jwt { it.subject(gildo.toString()) }) }.andExpect {
            status { isOk() }
            jsonPath("$.icon") { value("cruelty_free") }
        }
    }

    @Test
    fun `nome repetido entre categorias ativas responde CATEGORY_NAME_TAKEN, sem diferenciar maiusculas`() {
        create(gildo, """{"name":"moradia","color":"#000000","icon":"home","budgetGroup":"NEEDS"}""").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CATEGORY_NAME_TAKEN") }
        }

        create(other, """{"name":"Pets","color":"#000000","icon":"pets","budgetGroup":"WANTS"}""")
        create(gildo, """{"name":"Pets","color":"#000000","icon":"pets","budgetGroup":"WANTS"}""").andExpect {
            status { isCreated() }
        }
    }

    @Test
    fun `categoria arquivada sai da lista padrao e libera o nome`() {
        val moradia = idOf(gildo, "Moradia")

        action(gildo, moradia, "archive").andExpect {
            status { isOk() }
            jsonPath("$.archived") { value(true) }
        }
        list(gildo).andExpect { jsonPath("$[?(@.name == 'Moradia')]") { isEmpty() } }
        mvc.get("/v1/categories?includeArchived=true") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect { jsonPath("$[?(@.name == 'Moradia')].archived") { value(true) } }

        create(gildo, """{"name":"Moradia","color":"#000000","icon":"home","budgetGroup":"NEEDS"}""").andExpect {
            status { isCreated() }
        }
        action(gildo, moradia, "unarchive").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CATEGORY_NAME_TAKEN") }
        }
    }

    @Test
    fun `renomear para o nome de outra categoria ativa responde CATEGORY_NAME_TAKEN`() {
        val lazer = idOf(gildo, "Lazer")

        update(gildo, lazer, """{"name":"Viagens","color":"#000000","icon":"flight","budgetGroup":"WANTS"}""")
            .andExpect {
                status { isConflict() }
                jsonPath("$.code") { value("CATEGORY_NAME_TAKEN") }
            }
        update(gildo, lazer, """{"name":"LAZER","color":"#000000","icon":"flight","budgetGroup":"WANTS"}""")
            .andExpect {
                status { isOk() }
                jsonPath("$.name") { value("LAZER") }
            }
    }

    @Test
    fun `arquivar e reativar duas vezes nao muda o resultado`() {
        val lazer = idOf(gildo, "Lazer")

        action(gildo, lazer, "archive")
        action(gildo, lazer, "archive").andExpect { jsonPath("$.archived") { value(true) } }
        action(gildo, lazer, "unarchive")
        action(gildo, lazer, "unarchive").andExpect { jsonPath("$.archived") { value(false) } }
    }

    @Test
    fun `id que nao e UUID responde VALIDATION_FAILED`() {
        mvc.get("/v1/categories/abc") { with(jwt().jwt { it.subject(gildo.toString()) }) }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
        }
    }

    @Test
    fun `reativa categoria arquivada`() {
        val lazer = idOf(gildo, "Lazer")
        action(gildo, lazer, "archive")

        action(gildo, lazer, "unarchive").andExpect {
            status { isOk() }
            jsonPath("$.archived") { value(false) }
        }
    }

    @Test
    fun `exclui categoria`() {
        val viagens = idOf(gildo, "Viagens")

        mvc.delete("/v1/categories/$viagens") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect { status { isNoContent() } }

        assertThat(jdbc.queryForObject<Int>("select count(*) from categories where id = ?", viagens)).isZero()
    }

    @Test
    fun `categoria com despesas nao e excluida sem tratar as despesas`() {
        val lazer = idOf(gildo, "Lazer")
        createExpense(gildo, lazer, 5000, "2026-12-10")

        mvc.delete("/v1/categories/$lazer") { with(jwt().jwt { it.subject(gildo.toString()) }) }.andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("CATEGORY_IN_USE") }
        }
        action(gildo, lazer, "archive").andExpect { status { isOk() } }
    }

    @Test
    fun `excluir movendo as despesas para outra categoria ativa`() {
        val lazer = idOf(gildo, "Lazer")
        val restaurantes = idOf(gildo, "Restaurantes")
        val viagens = idOf(gildo, "Viagens")
        createExpense(gildo, lazer, 5000, "2026-12-10")
        createExpense(gildo, lazer, 7000, "2026-11-10")
        action(gildo, viagens, "archive")
        val asGildo = jwt().jwt { it.subject(gildo.toString()) }

        mvc.delete("/v1/categories/$lazer?moveExpensesTo=$viagens") { with(asGildo) }.andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }
        mvc.delete("/v1/categories/$lazer?moveExpensesTo=$lazer") { with(asGildo) }.andExpect {
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }
        mvc.delete("/v1/categories/$lazer?moveExpensesTo=${idOf(other, "Moradia")}") { with(asGildo) }.andExpect {
            jsonPath("$.code") { value("INVALID_CATEGORY") }
        }

        mvc.delete("/v1/categories/$lazer?moveExpensesTo=$restaurantes") { with(asGildo) }
            .andExpect { status { isNoContent() } }

        assertThat(jdbc.queryForObject<Int>("select count(*) from expenses where category_id = ?", restaurantes))
            .isEqualTo(2)
        assertThat(jdbc.queryForObject<Int>("select count(*) from categories where id = ?", lazer)).isZero()
    }

    @Test
    fun `total gasto por categoria no mes`() {
        val moradia = idOf(gildo, "Moradia")
        val lazer = idOf(gildo, "Lazer")
        createExpense(gildo, moradia, 150000, "2026-12-01")
        createExpense(gildo, lazer, 4990, "2026-12-15")
        createExpense(gildo, lazer, 10010, "2026-12-31")
        createExpense(gildo, lazer, 99999, "2026-11-30")
        createExpense(gildo, lazer, 99999, "2027-01-01")
        createExpense(other, idOf(other, "Lazer"), 77777, "2026-12-10")

        mvc.get("/v1/categories/spending?month=2026-12") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect {
                status { isOk() }
                jsonPath("$.length()") { value(2) }
                jsonPath("$[0].category.name") { value("Moradia") }
                jsonPath("$[0].totalCents") { value(150000) }
                jsonPath("$[1].category.name") { value("Lazer") }
                jsonPath("$[1].category.budgetGroup") { value("WANTS") }
                jsonPath("$[1].totalCents") { value(15000) }
            }
    }

    @Test
    fun `comparativo com o mes anterior calcula diferenca, variacao e destaques`() {
        val mercado = idOf(gildo, "Alimentação")
        val lazer = idOf(gildo, "Lazer")
        val moradia = idOf(gildo, "Moradia")
        val transporte = idOf(gildo, "Transporte")
        createExpense(gildo, mercado, 90000, "2026-11-10")
        createExpense(gildo, mercado, 108000, "2026-12-10")
        createExpense(gildo, lazer, 60000, "2026-11-20")
        createExpense(gildo, lazer, 39000, "2026-12-20")
        createExpense(gildo, moradia, 74800, "2026-12-05")
        createExpense(gildo, transporte, 57300, "2026-11-05")
        createExpense(other, idOf(other, "Lazer"), 77777, "2026-12-10")

        mvc.get("/v1/categories/comparison?month=2026-12") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect {
                status { isOk() }
                jsonPath("$.previousMonth") { value("2026-11") }
                jsonPath("$.totalCents") { value(221800) }
                jsonPath("$.previousTotalCents") { value(207300) }
                jsonPath("$.differenceCents") { value(14500) }
                jsonPath("$.changeBasisPoints") { value(699) }
                jsonPath("$.items.length()") { value(4) }
                jsonPath("$.items[0].category.name") { value("Moradia") }
                jsonPath("$.items[0].trend") { value("NEW") }
                jsonPath("$.items[0].changeBasisPoints") { doesNotExist() }
                jsonPath("$.items[1].category.name") { value("Transporte") }
                jsonPath("$.items[1].trend") { value("NONE") }
                jsonPath("$.items[1].differenceCents") { value(-57300) }
                jsonPath("$.items[2].category.name") { value("Lazer") }
                jsonPath("$.items[2].trend") { value("DOWN") }
                jsonPath("$.items[2].changeBasisPoints") { value(-3500) }
                jsonPath("$.items[3].category.name") { value("Alimentação") }
                jsonPath("$.items[3].trend") { value("UP") }
                jsonPath("$.items[3].changeBasisPoints") { value(2000) }
                jsonPath("$.biggestIncrease.category.name") { value("Alimentação") }
                jsonPath("$.biggestDecrease.category.name") { value("Transporte") }
            }
    }

    @Test
    fun `comparativo de janeiro usa dezembro do ano anterior`() {
        val lazer = idOf(gildo, "Lazer")
        createExpense(gildo, lazer, 3000, "2026-12-20")
        createExpense(gildo, lazer, 4000, "2027-01-10")

        mvc.get("/v1/categories/comparison?month=2027-01") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect {
                status { isOk() }
                jsonPath("$.previousMonth") { value("2026-12") }
                jsonPath("$.items[0].differenceCents") { value(1000) }
                jsonPath("$.items[0].changeBasisPoints") { value(3333) }
            }
    }

    @Test
    fun `comparativo sem despesas vem vazio`() {
        mvc.get("/v1/categories/comparison?month=2026-12") { with(jwt().jwt { it.subject(gildo.toString()) }) }
            .andExpect {
                status { isOk() }
                jsonPath("$.items.length()") { value(0) }
                jsonPath("$.changeBasisPoints") { doesNotExist() }
                jsonPath("$.biggestIncrease") { doesNotExist() }
            }
    }

    @Test
    fun `usuario nao enxerga nem altera categoria de outro`() {
        val moradiaDaOutra = idOf(other, "Moradia")
        val asGildo = jwt().jwt { it.subject(gildo.toString()) }

        mvc.get("/v1/categories/$moradiaDaOutra") { with(asGildo) }.andExpect {
            status { isNotFound() }
            jsonPath("$.code") { value("NOT_FOUND") }
        }
        mvc.put("/v1/categories/$moradiaDaOutra") {
            with(asGildo)
            contentType = MediaType.APPLICATION_JSON
            content = """{"name":"Hack","color":"#000000","icon":"home","budgetGroup":"NEEDS"}"""
        }.andExpect { status { isNotFound() } }
        action(gildo, moradiaDaOutra, "archive").andExpect { status { isNotFound() } }
        mvc.delete("/v1/categories/$moradiaDaOutra") { with(asGildo) }.andExpect { status { isNotFound() } }

        assertThat(jdbc.queryForObject<String>("select name from categories where id = ?", moradiaDaOutra))
            .isEqualTo("Moradia")
    }

    @Test
    fun `valida campos obrigatorios, cor e icone`() {
        create(gildo, """{"name":" ","color":"azul","icon":"Home!"}""").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
            jsonPath("$.errors[*].field") { value(hasItems("name", "color", "icon")) }
        }
    }

    @Test
    fun `categoria de despesa exige grupo 50-30-20 e a de receita nao`() {
        create(gildo, """{"name":"Sem grupo","color":"#112233","icon":"home"}""").andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("VALIDATION_FAILED") }
        }
        create(gildo, """{"name":"Bico","color":"#112233","icon":"payments","kind":"INCOME"}""").andExpect {
            status { isCreated() }
            jsonPath("$.kind") { value("INCOME") }
            jsonPath("$.budgetGroup") { value("UNCLASSIFIED") }
        }
    }

    @Test
    fun `editar categoria de receita mantem o tipo e o grupo, e recusa trocar o tipo`() {
        val id = UUID.fromString(
            json.readTree(
                mvc.get("/v1/categories?kind=INCOME") { with(jwt().jwt { it.subject(gildo.toString()) }) }
                    .andReturn().response.contentAsString,
            ).first { it["name"].asString() == "Extra" }["id"].asString(),
        )
        fun put(body: String) = mvc.put("/v1/categories/$id") {
            with(jwt().jwt { it.subject(gildo.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = body
        }
        put("""{"name":"Bicos","color":"#112233","icon":"payments"}""").andExpect {
            status { isOk() }
            jsonPath("$.kind") { value("INCOME") }
            jsonPath("$.budgetGroup") { value("UNCLASSIFIED") }
        }
        put("""{"name":"Bicos","color":"#112233","icon":"payments","kind":"EXPENSE","budgetGroup":"NEEDS"}""")
            .andExpect { status { isBadRequest() } }
    }

    @Test
    fun `receitas iniciais ficam fora da lista padrao de despesas`() {
        mvc.get("/v1/categories?kind=INCOME") { with(jwt().jwt { it.subject(gildo.toString()) }) }.andExpect {
            status { isOk() }
            jsonPath("$[*].name") { value(hasItems("Salário", "Extra", "Rendimento")) }
        }
        mvc.get("/v1/categories") { with(jwt().jwt { it.subject(gildo.toString()) }) }.andExpect {
            jsonPath("$[*].name") { value(org.hamcrest.Matchers.not(hasItems("Salário"))) }
        }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/categories").andExpect { status { isUnauthorized() } }
    }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        return UUID.fromString(json.readTree(body)["id"].asString())
    }

    private fun createExpense(user: UUID, categoryId: UUID, amountCents: Long, date: String) {
        mvc.post("/v1/expenses") {
            with(jwt().jwt { it.subject(user.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = """
                {"description":"Despesa","amountCents":$amountCents,"categoryId":"$categoryId",
                 "paymentMethod":"PIX","date":"$date","installmentCount":1}
            """
        }.andExpect { status { isCreated() } }
    }

    private fun list(user: UUID): ResultActionsDsl =
        mvc.get("/v1/categories") { with(jwt().jwt { it.subject(user.toString()) }) }

    private fun create(user: UUID, body: String): ResultActionsDsl =
        mvc.post("/v1/categories") {
            with(jwt().jwt { it.subject(user.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun update(user: UUID, id: UUID, body: String): ResultActionsDsl =
        mvc.put("/v1/categories/$id") {
            with(jwt().jwt { it.subject(user.toString()) })
            contentType = MediaType.APPLICATION_JSON
            content = body
        }

    private fun action(user: UUID, id: UUID, name: String): ResultActionsDsl =
        mvc.post("/v1/categories/$id/$name") { with(jwt().jwt { it.subject(user.toString()) }) }

    private fun idOf(user: UUID, name: String): UUID =
        checkNotNull(jdbc.queryForObject<UUID>("select id from categories where user_id = ? and name = ?", user, name))

    private fun ResultActionsDsl.id(): UUID =
        UUID.fromString(json.readTree(andReturn().response.contentAsString)["id"].asString())
}
