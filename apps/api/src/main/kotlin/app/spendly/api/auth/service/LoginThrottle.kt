package app.spendly.api.auth.service

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import java.sql.Timestamp
import java.time.Duration
import java.time.Instant
import org.springframework.jdbc.core.JdbcTemplate
import org.springframework.stereotype.Component
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional

private const val MAX_FAILURES = 5
private val WINDOW: Duration = Duration.ofMinutes(15)
private val LOCK: Duration = Duration.ofMinutes(15)
private const val MAX_KEY_LENGTH = 254

/**
 * Limite por e-mail guardado no banco: a API roda em várias instâncias do Cloud Run, então contador em memória
 * não vale. Falhas contam também para e-mails que não existem, para não revelar quem tem conta.
 */
@Component
internal class LoginThrottle(private val jdbc: JdbcTemplate) {

    @Transactional(propagation = Propagation.REQUIRES_NEW, readOnly = true)
    fun ensureAllowed(email: String) {
        val lockedUntil = jdbc.query(
            "select locked_until from login_attempts where email = ?",
            { rs, _ -> rs.getTimestamp(1)?.toInstant() },
            key(email),
        ).firstOrNull()
        if (lockedUntil != null && lockedUntil.isAfter(Instant.now())) {
            throw ApiException(ErrorCode.TOO_MANY_LOGIN_ATTEMPTS)
        }
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun recordFailure(email: String) {
        val now = Timestamp.from(Instant.now())
        val windowStart = Timestamp.from(Instant.now().minus(WINDOW))
        val lockUntil = Timestamp.from(Instant.now().plus(LOCK))
        jdbc.update("delete from login_attempts where window_started_at < ? and (locked_until is null or locked_until < ?)", windowStart, now)
        jdbc.update(
            """
            insert into login_attempts (email, failures, window_started_at, locked_until)
            values (?, 1, ?, null)
            on conflict (email) do update set
              failures = case when login_attempts.window_started_at < ? then 1 else login_attempts.failures + 1 end,
              window_started_at = case when login_attempts.window_started_at < ? then ? else login_attempts.window_started_at end,
              locked_until = case
                when (case when login_attempts.window_started_at < ? then 1 else login_attempts.failures + 1 end) >= ?
                  then ? else login_attempts.locked_until end
            """.trimIndent(),
            key(email), now, windowStart, windowStart, now, windowStart, MAX_FAILURES, lockUntil,
        )
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun clear(email: String) {
        jdbc.update("delete from login_attempts where email = ?", key(email))
    }

    private fun key(email: String) = email.trim().lowercase().take(MAX_KEY_LENGTH)
}
