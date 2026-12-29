package app.spendly.api.auth.ratelimit

import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneOffset
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class FixedWindowRateLimiterTest {

    private class MutableClock(var now: Instant) : Clock() {
        override fun getZone() = ZoneOffset.UTC
        override fun withZone(zone: java.time.ZoneId?) = this
        override fun instant() = now
    }

    private val clock = MutableClock(Instant.parse("2026-12-29T10:00:00Z"))
    private val limiter = FixedWindowRateLimiter(clock)
    private val window = Duration.ofMinutes(15)

    @Test
    fun `deixa passar ate o limite e bloqueia a tentativa seguinte`() {
        repeat(3) { assertThat(limiter.hit("login:1.1.1.1", 3, window)).isNull() }
        assertThat(limiter.hit("login:1.1.1.1", 3, window)).isEqualTo(window)
    }

    @Test
    fun `cada chave tem a sua contagem`() {
        repeat(3) { limiter.hit("login:1.1.1.1", 3, window) }
        assertThat(limiter.hit("login:2.2.2.2", 3, window)).isNull()
        assertThat(limiter.hit("register:1.1.1.1", 3, window)).isNull()
    }

    @Test
    fun `libera de novo quando a janela termina`() {
        repeat(4) { limiter.hit("login:1.1.1.1", 3, window) }
        clock.now = clock.now.plus(window).plusSeconds(1)
        assertThat(limiter.hit("login:1.1.1.1", 3, window)).isNull()
    }

    @Test
    fun `informa quanto falta para liberar`() {
        repeat(3) { limiter.hit("k", 3, window) }
        clock.now = clock.now.plusSeconds(60)
        assertThat(limiter.hit("k", 3, window)).isEqualTo(Duration.ofMinutes(14))
    }
}
