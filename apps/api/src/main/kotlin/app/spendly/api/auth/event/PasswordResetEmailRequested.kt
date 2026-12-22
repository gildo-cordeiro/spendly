package app.spendly.api.auth.event

internal data class PasswordResetEmailRequested(val email: String, val name: String, val token: String) {

    override fun toString() = "PasswordResetEmailRequested[email=$email]"
}
