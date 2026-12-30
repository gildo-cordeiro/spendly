package app.spendly.api.job

import app.spendly.api.TestcontainersConfig
import java.sql.Timestamp
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Import
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.test.context.ActiveProfiles

@SpringBootTest
@ActiveProfiles("test")
@Import(TestcontainersConfig::class)
class SessionCleanupJobTest(
    @Autowired private val job: SessionCleanupJob,
    @Autowired private val jdbc: JdbcTemplate,
) {
    private val userId = UUID.randomUUID()

    @BeforeEach
    fun setUp() {
        cleanUp()
        jdbc.update(
            "insert into users (id, name, email, password_hash, created_at, updated_at) values (?, 'Gildo', 'cleanup@example.com', 'x', now(), now())",
            userId,
        )
    }

    @AfterEach
    fun cleanUp() {
        jdbc.update("delete from login_attempts")
        jdbc.update("delete from refresh_tokens")
        jdbc.update("delete from auth_sessions")
        jdbc.update("delete from oauth_authorization_codes")
        jdbc.update("delete from oauth_clients")
        jdbc.update("delete from users where email = 'cleanup@example.com'")
    }

    @Test
    fun `apaga token vencido ha mais de 7 dias e a sessao que ficou sem token, e preserva o resto`() {
        val oldSession = session(createdDaysAgo = 60)
        token(oldSession, expiresInDays = -10)
        val liveSession = session(createdDaysAgo = 60)
        token(liveSession, expiresInDays = -10)
        token(liveSession, expiresInDays = 20)
        val recentlyExpired = session(createdDaysAgo = 35)
        token(recentlyExpired, expiresInDays = -3)
        val revokedWithValidToken = session(createdDaysAgo = 5, revoked = true)
        token(revokedWithValidToken, expiresInDays = 25)
        val brandNew = session(createdDaysAgo = 0)

        val result = job.run()

        assertThat(result.refreshTokens).isEqualTo(2)
        assertThat(result.sessions).isEqualTo(1)
        assertThat(sessionIds()).containsExactlyInAnyOrder(liveSession, recentlyExpired, revokedWithValidToken, brandNew)
        assertThat(tokenCount()).isEqualTo(3)
    }

    @Test
    fun `apaga contadores de login antigos e mantem bloqueios vigentes`() {
        val old = Timestamp.from(Instant.now().minus(3, ChronoUnit.DAYS))
        jdbc.update("insert into login_attempts (email, failures, window_started_at, locked_until) values ('velho@example.com', 2, ?, null)", old)
        jdbc.update(
            "insert into login_attempts (email, failures, window_started_at, locked_until) values ('bloqueado@example.com', 5, ?, ?)",
            old,
            Timestamp.from(Instant.now().plus(5, ChronoUnit.MINUTES)),
        )

        val result = job.run()

        assertThat(result.loginAttempts).isEqualTo(1)
        assertThat(jdbc.queryForList("select email from login_attempts", String::class.java)).containsExactly("bloqueado@example.com")
    }

    @Test
    fun `apaga codigo OAuth vencido e cliente sem sessao, e preserva o que ainda e usado`() {
        val used = oauthClient(createdDaysAgo = 10)
        val liveSession = session(createdDaysAgo = 10)
        jdbc.update("update auth_sessions set oauth_client_id = ? where id = ?", used, liveSession)
        token(liveSession, expiresInDays = 20)
        val abandoned = oauthClient(createdDaysAgo = 40)
        val fresh = oauthClient(createdDaysAgo = 10)
        val withRecentCode = oauthClient(createdDaysAgo = 10)
        oauthCode(withRecentCode, expiresInMinutes = 1)
        val withOldCode = oauthClient(createdDaysAgo = 40)
        oauthCode(withOldCode, expiresInMinutes = -3 * 24 * 60)

        val result = job.run()

        assertThat(result.oauthCodes).isEqualTo(1)
        assertThat(result.oauthClients).isEqualTo(2)
        assertThat(jdbc.queryForList("select id from oauth_clients", UUID::class.java))
            .containsExactlyInAnyOrder(used, fresh, withRecentCode)
        assertThat(abandoned).isNotIn(jdbc.queryForList("select id from oauth_clients", UUID::class.java))
    }

    private fun oauthClient(createdDaysAgo: Long): UUID {
        val id = UUID.randomUUID()
        val created = Timestamp.from(Instant.now().minus(createdDaysAgo, ChronoUnit.DAYS).minusSeconds(60))
        jdbc.update(
            "insert into oauth_clients (id, name, redirect_uris, created_at) values (?, 'Claude', array['https://claude.ai/cb'], ?)",
            id, created,
        )
        return id
    }

    private fun oauthCode(clientId: UUID, expiresInMinutes: Long) {
        jdbc.update(
            "insert into oauth_authorization_codes (id, code_hash, client_id, user_id, redirect_uri, code_challenge, expires_at, created_at) " +
                "values (?, ?, ?, ?, 'https://claude.ai/cb', 'c', ?, now())",
            UUID.randomUUID(), UUID.randomUUID().toString().replace("-", ""), clientId, userId,
            Timestamp.from(Instant.now().plus(expiresInMinutes, ChronoUnit.MINUTES)),
        )
    }

    private fun session(createdDaysAgo: Long, revoked: Boolean = false): UUID {
        val id = UUID.randomUUID()
        val created = Timestamp.from(Instant.now().minus(createdDaysAgo, ChronoUnit.DAYS).minusSeconds(60))
        jdbc.update(
            "insert into auth_sessions (id, user_id, created_at, last_used_at, revoked_at) values (?, ?, ?, ?, ?)",
            id, userId, created, created, if (revoked) created else null,
        )
        return id
    }

    private fun token(sessionId: UUID, expiresInDays: Long) {
        val expires = Timestamp.from(Instant.now().plus(expiresInDays, ChronoUnit.DAYS))
        jdbc.update(
            "insert into refresh_tokens (id, session_id, token_hash, expires_at, created_at) values (?, ?, ?, ?, now())",
            UUID.randomUUID(), sessionId, UUID.randomUUID().toString().replace("-", "") + "0".repeat(32), expires,
        )
    }

    private fun sessionIds() = jdbc.queryForList("select id from auth_sessions", UUID::class.java)

    private fun tokenCount() = jdbc.queryForObject("select count(*) from refresh_tokens", Int::class.java)
}
