package app.spendly.api.sharedaccount

import app.spendly.api.TestcontainersConfig
import java.util.UUID
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.assertThrows
import org.springframework.dao.DuplicateKeyException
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
import org.springframework.test.web.servlet.get
import org.springframework.test.web.servlet.post
import tools.jackson.databind.ObjectMapper

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class SharedAccountTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
) {
    private lateinit var gildo: UUID
    private lateinit var other: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        other = register("Outra", "outra@example.com")
    }

    @AfterEach
    fun clean() {
        jdbc.update("delete from incomes")
        jdbc.update("delete from monthly_plans")
        jdbc.update("delete from password_reset_tokens")
        jdbc.update("delete from expense_installments")
        jdbc.update("delete from expenses")
        jdbc.update("delete from categories")
        jdbc.update("delete from shared_account_members")
        jdbc.update("delete from shared_accounts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from users")
    }

    @Test
    fun `quem cria a conta compartilhada entra como integrante`() {
        create(gildo, "Casa").andExpect {
            status { isCreated() }
            jsonPath("$.name") { value("Casa") }
            jsonPath("$.members.length()") { value(1) }
            jsonPath("$.members[0].userId") { value(gildo.toString()) }
            jsonPath("$.members[0].name") { value("Gildo") }
        }
        mvc.get("/v1/shared-account") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.name") { value("Casa") }
        }
    }

    @Test
    fun `usuario sem conta compartilhada recebe 404`() {
        mvc.get("/v1/shared-account") { with(asUser(other)) }.andExpect {
            status { isNotFound() }
            jsonPath("$.code") { value("NOT_FOUND") }
        }
    }

    @Test
    fun `a conta de um usuario nao aparece para outro`() {
        create(gildo, "Casa")
        mvc.get("/v1/shared-account") { with(asUser(other)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `usuario so participa de uma conta compartilhada`() {
        create(gildo, "Casa")
        create(gildo, "Outra casa").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("ALREADY_IN_SHARED_ACCOUNT") }
        }
        check(count("shared_accounts") == 1L)
    }

    @Test
    fun `nome e obrigatorio e limitado a 60 caracteres`() {
        create(gildo, " ").andExpect { status { isBadRequest() } }
        create(gildo, "x".repeat(61)).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `exige autenticacao`() {
        mvc.get("/v1/shared-account").andExpect { status { isUnauthorized() } }
    }

    @Test
    fun `planejamento pessoal e compartilhado do mesmo mes coexistem`() {
        create(gildo, "Casa")
        val sharedId = jdbc.queryForObject<UUID>("select id from shared_accounts")
        jdbc.update(
            "insert into monthly_plans (id, user_id, plan_month, needs_basis_points, wants_basis_points, " +
                "savings_basis_points, created_at, updated_at) values (?, ?, '2026-12-01', 5000, 3000, 2000, now(), now())",
            UUID.randomUUID(), gildo,
        )
        jdbc.update(
            "insert into monthly_plans (id, user_id, shared_account_id, plan_month, needs_basis_points, " +
                "wants_basis_points, savings_basis_points, created_at, updated_at) " +
                "values (?, ?, ?, '2026-12-01', 6000, 2000, 2000, now(), now())",
            UUID.randomUUID(), gildo, sharedId,
        )
        assertThrows<DuplicateKeyException> {
            jdbc.update(
                "insert into monthly_plans (id, user_id, shared_account_id, plan_month, needs_basis_points, " +
                    "wants_basis_points, savings_basis_points, created_at, updated_at) " +
                    "values (?, ?, ?, '2026-12-01', 7000, 2000, 1000, now(), now())",
                UUID.randomUUID(), other, sharedId,
            )
        }
        check(count("monthly_plans") == 2L) { "planejamento pessoal e compartilhado do mesmo mês devem coexistir" }
    }

    private fun count(table: String): Long = jdbc.queryForObject<Long>("select count(*) from $table")!!

    private fun create(user: UUID, name: String) = mvc.post("/v1/shared-account") {
        with(asUser(user))
        contentType = MediaType.APPLICATION_JSON
        content = """{"name": "$name"}"""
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
