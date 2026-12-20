package app.spendly.api.auth.event

internal data class PasswordResetRequested(val email: String, val name: String, val token: String) {

    override fun toString() = "PasswordResetRequested[email=$email]"
}
