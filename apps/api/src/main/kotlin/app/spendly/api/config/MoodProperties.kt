package app.spendly.api.config

import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.boot.context.properties.EnableConfigurationProperties
import org.springframework.boot.context.properties.bind.DefaultValue
import org.springframework.context.annotation.Configuration

private const val FULL_BASIS_POINTS = 10_000

@ConfigurationProperties(prefix = "spendly.mood")
class MoodProperties(
    @DefaultValue("8000") val nearLimitBasisPoints: Int,
    @DefaultValue("5000") val healthyBasisPoints: Int,
    @DefaultValue("2000") val goalToleranceBasisPoints: Int,
) {
    init {
        require(nearLimitBasisPoints in 2..FULL_BASIS_POINTS) {
            "spendly.mood.near-limit-basis-points precisa estar entre 2 e $FULL_BASIS_POINTS."
        }
        require(goalToleranceBasisPoints in 0 until FULL_BASIS_POINTS) {
            "spendly.mood.goal-tolerance-basis-points precisa estar entre 0 e ${FULL_BASIS_POINTS - 1}."
        }
        require(healthyBasisPoints in 1 until nearLimitBasisPoints) {
            "spendly.mood.healthy-basis-points precisa ser menor que near-limit-basis-points."
        }
    }
}

@Configuration
@EnableConfigurationProperties(MoodProperties::class)
internal class MoodConfig
