package app.spendly.api.sharedaccount.event

internal data class InvitationCreated(
    val email: String,
    val inviterName: String,
    val accountName: String,
    val token: String,
) {

    override fun toString() = "InvitationCreated[email=$email]"
}
