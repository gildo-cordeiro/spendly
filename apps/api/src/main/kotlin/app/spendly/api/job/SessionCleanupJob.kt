package app.spendly.api.job

import java.sql.Timestamp
import java.time.Duration
import java.time.Instant
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Transactional

/** Quanto tempo depois de vencido um refresh token ainda fica no banco (a tela de sessões e o reuso dependem dele). */
private val EXPIRED_TOKEN_RETENTION: Duration = Duration.ofDays(7)
private val NEW_SESSION_GRACE: Duration = Duration.ofDays(1)
private val OLD_ATTEMPTS_RETENTION: Duration = Duration.ofDays(1)
private val UNUSED_OAUTH_CLIENT_RETENTION: Duration = Duration.ofDays(30)
private val OLD_OAUTH_CODE_RETENTION: Duration = Duration.ofDays(1)

data class SessionCleanupResult(
    val refreshTokens: Int,
    val sessions: Int,
    val loginAttempts: Int,
    val oauthCodes: Int = 0,
    val oauthClients: Int = 0,
)

/**
 * Apaga o que só ocupa espaço no Postgres gratuito: refresh tokens vencidos há mais de 7 dias, as sessões que ficaram
 * sem nenhum token (revogadas ou abandonadas), contadores de login antigos, códigos de autorização do conector já
 * vencidos e clientes OAuth registrados que nunca chegaram a ter sessão. Sessão em uso sempre tem token vigente.
 */
@Component
class SessionCleanupJob(private val jdbc: JdbcTemplate) {

    @Transactional
    fun run(): SessionCleanupResult {
        val now = Instant.now()
        val tokens = jdbc.update(
            "delete from refresh_tokens where expires_at < ?",
            Timestamp.from(now.minus(EXPIRED_TOKEN_RETENTION)),
        )
        val sessions = jdbc.update(
            """
            delete from auth_sessions s
            where s.created_at < ? and not exists (select 1 from refresh_tokens t where t.session_id = s.id)
            """.trimIndent(),
            Timestamp.from(now.minus(NEW_SESSION_GRACE)),
        )
        val attempts = jdbc.update(
            "delete from login_attempts where window_started_at < ? and (locked_until is null or locked_until < ?)",
            Timestamp.from(now.minus(OLD_ATTEMPTS_RETENTION)),
            Timestamp.from(now),
        )
        val oauthCodes = jdbc.update(
            "delete from oauth_authorization_codes where expires_at < ?",
            Timestamp.from(now.minus(OLD_OAUTH_CODE_RETENTION)),
        )
        val oauthClients = jdbc.update(
            """
            delete from oauth_clients c
            where c.created_at < ?
              and not exists (select 1 from auth_sessions s where s.oauth_client_id = c.id)
              and not exists (select 1 from oauth_authorization_codes a where a.client_id = c.id)
            """.trimIndent(),
            Timestamp.from(now.minus(UNUSED_OAUTH_CLIENT_RETENTION)),
        )
        return SessionCleanupResult(tokens, sessions, attempts, oauthCodes, oauthClients)
    }
}
