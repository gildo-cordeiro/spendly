package app.spendly.api.config

import java.time.ZoneId

/** Fuso em que datas do usuário são interpretadas enquanto a conta não guarda um fuso próprio (ADR 0003). */
object UserTimeZone {
    val zone: ZoneId = ZoneId.of("America/Fortaleza")
}
