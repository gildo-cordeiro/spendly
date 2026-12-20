package app.spendly.api.auth.event

internal data class VerificationEmailRequested(val email: String, val name: String, val token: String) {

    override fun toString() = "VerificationEmailRequested[email=$email]"
}
