package app.spendly.api.user.domain

enum class MascotCharacter { PENNY, MAX }

enum class MascotColor(val hex: String) {
    PURPLE("#7058C8"),
    LILAC("#A99AE8"),
    BLUE("#5487CC"),
    MINT("#70C6A5"),
    SOFT_YELLOW("#F4C56E"),
    CORAL("#EF858C"),
    ;

    companion object {
        fun fromHex(hex: String): MascotColor? = entries.firstOrNull { it.hex.equals(hex, ignoreCase = true) }
    }
}

data class Mascot(val character: MascotCharacter, val color: MascotColor)
