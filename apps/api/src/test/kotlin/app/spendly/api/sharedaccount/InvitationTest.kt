package app.spendly.api.sharedaccount

import app.spendly.api.TestcontainersConfig
import app.spendly.api.auth.token.OpaqueTokens
import app.spendly.api.email.EmailMessage
import app.spendly.api.email.EmailSender
import java.util.UUID
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.context.annotation.Primary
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
import tools.jackson.databind.ObjectMapper

private val TOKEN_IN_LINK = Regex("token=([A-Za-z0-9_-]+)")

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(TestcontainersConfig::class, InvitationTest.CapturingEmailConfig::class)
class InvitationTest(
    @Autowired private val mvc: MockMvc,
    @Autowired private val jdbc: JdbcTemplate,
    @Autowired private val json: ObjectMapper,
    @Autowired private val emails: CapturingEmailSender,
) {

    @TestConfiguration(proxyBeanMethods = false)
    class CapturingEmailConfig {

        @Bean
        @Primary
        fun capturingEmailSender() = CapturingEmailSender()
    }

    class CapturingEmailSender : EmailSender {

        val sent = mutableListOf<EmailMessage>()

        @Synchronized
        override fun send(message: EmailMessage) {
            sent += message
        }
    }

    private lateinit var gildo: UUID
    private lateinit var parceira: UUID
    private lateinit var intrusa: UUID

    @BeforeEach
    fun setUp() {
        clean()
        gildo = register("Gildo", "gildo@example.com")
        parceira = register("Parceira", "parceira@example.com")
        intrusa = register("Intrusa", "intrusa@example.com")
        create(gildo, "Casa")
        emails.sent.clear()
    }

    @AfterEach
    fun clean() {
        jdbc.update("delete from categories")
        jdbc.update("delete from shared_account_invitations")
        jdbc.update("delete from shared_account_members")
        jdbc.update("delete from shared_accounts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from email_verification_tokens")
        jdbc.update("delete from users")
        emails.sent.clear()
    }

    @Test
    fun `convida por e-mail e guarda so o hash do token`() {
        invite(gildo, "Parceira@Example.com").andExpect {
            status { isCreated() }
            jsonPath("$.email") { value("parceira@example.com") }
            jsonPath("$.status") { value("PENDING") }
        }

        val email = emails.sent.single()
        assertThat(email.to).isEqualTo("parceira@example.com")
        assertThat(email.textBody).contains("convite?token=").contains("Casa")
        val stored = jdbc.queryForList<String>("select token_hash from shared_account_invitations")
        assertThat(stored).containsExactly(OpaqueTokens.hash(lastToken())).doesNotContain(lastToken())
    }

    @Test
    fun `a resposta nao revela se o e-mail ja tem conta`() {
        val existing = invite(gildo, "parceira@example.com").andReturn().response.contentAsString
        ageInvitations()
        val unknown = invite(gildo, "ninguem@example.com").andReturn().response.contentAsString

        assertThat(json.readTree(existing).size()).isEqualTo(json.readTree(unknown).size())
        assertThat(json.readTree(existing)["status"].asString()).isEqualTo(json.readTree(unknown)["status"].asString())
        assertThat(emails.sent).hasSize(2)
    }

    @Test
    fun `aceitar exige o e-mail convidado e confirmacao explicita`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()

        mvc.get("/v1/shared-account") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
        inspect(parceira, token).andExpect {
            status { isOk() }
            jsonPath("$.accountName") { value("Casa") }
            jsonPath("$.invitedByName") { value("Gildo") }
        }
        accept(parceira, token).andExpect {
            status { isOk() }
            jsonPath("$.members.length()") { value(2) }
        }
        mvc.get("/v1/shared-account") { with(asUser(parceira)) }.andExpect { status { isOk() } }
    }

    @Test
    fun `conta sem e-mail verificado nao ve nem aceita o convite`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()
        jdbc.update("update users set email_verified_at = null where id = ?", parceira)

        inspect(parceira, token).andExpect { status { isBadRequest() } }
        accept(parceira, token).andExpect { status { isBadRequest() } }

        verifyEmail(parceira)
        accept(parceira, token).andExpect { status { isOk() } }
    }

    @Test
    fun `outra pessoa com o token nao consegue ver nem aceitar`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()

        inspect(intrusa, token).andExpect { status { isBadRequest() } }
        accept(intrusa, token).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_INVITATION") }
        }
        mvc.get("/v1/shared-account") { with(asUser(intrusa)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `o convite so pode ser usado uma vez`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()
        accept(parceira, token).andExpect { status { isOk() } }

        accept(parceira, token).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `convite expirado e recusado`() {
        invite(gildo, "parceira@example.com")
        jdbc.update("update shared_account_invitations set expires_at = now() - interval '1 minute'")

        accept(parceira, lastToken()).andExpect {
            status { isBadRequest() }
            jsonPath("$.code") { value("INVALID_INVITATION") }
        }
    }

    @Test
    fun `recusar encerra o convite sem entrar na conta`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()

        mvc.post("/v1/shared-account/invitations/decline") {
            with(asUser(parceira))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token"}"""
        }.andExpect { status { isNoContent() } }

        accept(parceira, token).andExpect { status { isBadRequest() } }
        mvc.get("/v1/shared-account") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
    }

    @Test
    fun `integrante lista e cancela o convite pendente`() {
        val id = json.readTree(invite(gildo, "parceira@example.com").andReturn().response.contentAsString)["id"].asString()
        val token = lastToken()

        mvc.get("/v1/shared-account/invitations") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(1) }
        }
        mvc.delete("/v1/shared-account/invitations/$id") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }
        mvc.get("/v1/shared-account/invitations") { with(asUser(gildo)) }.andExpect {
            jsonPath("$.length()") { value(0) }
        }
        accept(parceira, token).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `novo convite cancela o pendente e respeita o intervalo minimo`() {
        invite(gildo, "parceira@example.com")
        val first = lastToken()

        invite(gildo, "parceira@example.com").andExpect {
            status { isTooManyRequests() }
            jsonPath("$.code") { value("INVITATION_TOO_SOON") }
        }
        ageInvitations()
        invite(gildo, "parceira@example.com").andExpect { status { isCreated() } }

        accept(parceira, first).andExpect { status { isBadRequest() } }
        accept(parceira, lastToken()).andExpect { status { isOk() } }
    }

    @Test
    fun `so integrantes convidam e a conta tem no maximo duas pessoas`() {
        invite(parceira, "intrusa@example.com").andExpect { status { isNotFound() } }

        invite(gildo, "parceira@example.com")
        accept(parceira, lastToken()).andExpect { status { isOk() } }
        ageInvitations()

        invite(gildo, "intrusa@example.com").andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("SHARED_ACCOUNT_FULL") }
        }
    }

    @Test
    fun `nao convida o proprio e-mail`() {
        invite(gildo, "Gildo@example.com").andExpect { status { isBadRequest() } }
        check(emails.sent.isEmpty())
    }

    @Test
    fun `quem ja esta numa conta nao aceita outro convite`() {
        create(parceira, "Outra casa")
        invite(gildo, "parceira@example.com")

        accept(parceira, lastToken()).andExpect {
            status { isConflict() }
            jsonPath("$.code") { value("ALREADY_IN_SHARED_ACCOUNT") }
        }
        check(jdbc.queryForObject<Long>("select count(*) from shared_account_members")!! == 2L)
    }

    @Test
    fun `quem sai perde o acesso, o outro fica e pode convidar de novo`() {
        invite(gildo, "parceira@example.com")
        accept(parceira, lastToken())
        ageInvitations()

        mvc.delete("/v1/shared-account/membership") { with(asUser(parceira)) }.andExpect { status { isNoContent() } }

        mvc.get("/v1/shared-account") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
        mvc.get("/v1/shared-account/invitations") { with(asUser(parceira)) }.andExpect { status { isNotFound() } }
        invite(parceira, "intrusa@example.com").andExpect { status { isNotFound() } }
        mvc.get("/v1/shared-account") { with(asUser(gildo)) }.andExpect {
            status { isOk() }
            jsonPath("$.members.length()") { value(1) }
        }
        invite(gildo, "intrusa@example.com").andExpect { status { isCreated() } }
        accept(intrusa, lastToken()).andExpect { status { isOk() } }
    }

    @Test
    fun `quem sai pode entrar em outra conta`() {
        invite(gildo, "parceira@example.com")
        accept(parceira, lastToken())
        mvc.delete("/v1/shared-account/membership") { with(asUser(parceira)) }.andExpect { status { isNoContent() } }

        create(parceira, "Nova casa")
    }

    @Test
    fun `sair cancela os convites pendentes de quem saiu`() {
        invite(gildo, "parceira@example.com")
        val token = lastToken()

        mvc.delete("/v1/shared-account/membership") { with(asUser(gildo)) }.andExpect { status { isNoContent() } }

        accept(parceira, token).andExpect { status { isBadRequest() } }
    }

    @Test
    fun `quem nao esta numa conta nao tem o que sair`() {
        mvc.delete("/v1/shared-account/membership") { with(asUser(intrusa)) }.andExpect { status { isNotFound() } }
    }

    private fun lastToken(): String = emails.sent.last { it.subject.contains("convidou") }
        .let { checkNotNull(TOKEN_IN_LINK.find(it.textBody)).groupValues[1] }

    private fun ageInvitations() {
        jdbc.update("update shared_account_invitations set created_at = created_at - interval '5 minutes'")
    }

    private fun invite(user: UUID, email: String): ResultActionsDsl = mvc.post("/v1/shared-account/invitations") {
        with(asUser(user))
        contentType = MediaType.APPLICATION_JSON
        content = """{"email": "$email"}"""
    }

    private fun inspect(user: UUID, token: String) = tokenCall("inspect", user, token)

    private fun accept(user: UUID, token: String) = tokenCall("accept", user, token)

    private fun tokenCall(action: String, user: UUID, token: String) =
        mvc.post("/v1/shared-account/invitations/$action") {
            with(asUser(user))
            contentType = MediaType.APPLICATION_JSON
            content = """{"token": "$token"}"""
        }

    private fun create(user: UUID, name: String) = mvc.post("/v1/shared-account") {
        with(asUser(user))
        contentType = MediaType.APPLICATION_JSON
        content = """{"name": "$name"}"""
    }.andExpect { status { isCreated() } }

    private fun register(name: String, email: String): UUID {
        val body = mvc.post("/v1/auth/register") {
            contentType = MediaType.APPLICATION_JSON
            content = """{"name": "$name", "email": "$email", "password": "senha-forte-123"}"""
        }.andExpect { status { isCreated() } }.andReturn().response.contentAsString
        val id = UUID.fromString(json.readTree(body)["id"].asString())
        verifyEmail(id)
        return id
    }

    private fun verifyEmail(user: UUID) {
        jdbc.update("update users set email_verified_at = now() where id = ?", user)
    }

    private fun asUser(user: UUID) = jwt().jwt { it.subject(user.toString()) }
}
