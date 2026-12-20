package app.spendly.api.summary.service

internal object BasisPoints {
    private const val FULL = 10_000L

    // Maior resto: arredonda para baixo e distribui os pontos que faltam pelos maiores restos, para somar 100%.
    fun distribute(parts: List<Long>): List<Int> {
        val total = parts.sum()
        if (total == 0L) return parts.map { 0 }
        val floors = parts.map { it * FULL / total }
        val missing = (FULL - floors.sum()).toInt()
        val bumped = parts.indices
            .sortedByDescending { (parts[it] * FULL) % total }
            .take(missing)
            .toSet()
        return floors.mapIndexed { index, floor -> floor.toInt() + if (index in bumped) 1 else 0 }
    }
}
