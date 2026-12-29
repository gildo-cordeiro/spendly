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

data class SessionCleanupResult(val refreshTokens: Int, val sessions: Int, val loginAttempts: Int)

/**
 * Apaga o que só ocupa espaço no Postgres gratuito: refresh tokens vencidos há mais de 7 dias, as sessões que ficaram
 * sem nenhum token (revogadas ou abandonadas) e contadores de login antigos. Sessão em uso sempre tem token vigente.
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
        return SessionCleanupResult(tokens, sessions, attempts)
    }
}
