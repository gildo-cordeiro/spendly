package app.spendly.api.auth.ratelimit

import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.util.concurrent.ConcurrentHashMap

private const val SWEEP_THRESHOLD = 10_000

/**
 * Contador por janela fixa em memória, sem custo. Cada instância do Cloud Run conta sozinha, então o limite real
 * pode chegar a (instâncias × limite); o bloqueio por e-mail do login fica no banco justamente por isso.
 */
internal class FixedWindowRateLimiter(private val clock: Clock = Clock.systemUTC()) {

    private class Window(val endsAt: Instant, var hits: Int)

    private val windows = ConcurrentHashMap<String, Window>()

    /** Registra uma tentativa e devolve quanto falta para liberar se passou do limite, ou null se pode seguir. */
    fun hit(key: String, limit: Int, window: Duration): Duration? {
        val now = clock.instant()
        if (windows.size > SWEEP_THRESHOLD) {
            windows.values.removeIf { !it.endsAt.isAfter(now) }
        }
        var retryAfter: Duration? = null
        windows.compute(key) { _, current ->
            val active = current?.takeIf { it.endsAt.isAfter(now) } ?: Window(now.plus(window), 0)
            active.hits++
            if (active.hits > limit) retryAfter = Duration.between(now, active.endsAt)
            active
        }
        return retryAfter
    }
}
