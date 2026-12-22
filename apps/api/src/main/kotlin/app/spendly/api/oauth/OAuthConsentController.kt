package app.spendly.api.oauth

import app.spendly.api.auth.service.AuthenticationService
import app.spendly.api.auth.token.SESSION_CLAIM
import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import app.spendly.api.user.web.userId
import io.swagger.v3.oas.annotations.Operation
import io.swagger.v3.oas.annotations.media.Schema
import io.swagger.v3.oas.annotations.security.SecurityRequirement
import io.swagger.v3.oas.annotations.tags.Tag
import jakarta.validation.Valid
import jakarta.validation.constraints.NotBlank
import jakarta.validation.constraints.NotNull
import java.net.URI
import java.util.UUID
import org.springframework.http.MediaType
import org.springframework.security.core.annotation.AuthenticationPrincipal
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

private val PERMISSIONS = listOf(
    "Lançar despesas (à vista, parceladas e em lote) e receitas na sua conta",
    "Consultar categorias, cartões, despesas do mês e o resumo do mês",
)

@Schema(name = "ConnectorAuthorizationRequest")
data class ConnectorAuthorizationRequest(
    @field:NotBlank val clientId: String?,
    @field:NotBlank val redirectUri: String?,
    @field:NotBlank val responseType: String?,
    @field:NotBlank val codeChallenge: String?,
    @field:NotBlank val codeChallengeMethod: String?,
    val state: String? = null,
)

@Schema(name = "ConnectorAuthorizationDecision")
data class ConnectorAuthorizationDecision(
    @field:Valid @field:NotNull val request: ConnectorAuthorizationRequest?,
    @field:NotNull @field:Schema(description = "true autoriza; false recusa e devolve access_denied ao aplicativo")
    val approve: Boolean?,
)

@Schema(name = "ConnectorAuthorizationPreview")
data class ConnectorAuthorizationPreview(
    @field:Schema(description = "Nome que o aplicativo deu ao se registrar; não é verificado") val clientName: String,
    @field:Schema(description = "Endereço para onde o navegador volta depois da resposta") val redirectUri: String,
    val redirectHost: String,
    @field:Schema(description = "O que a conexão libera") val permissions: List<String>,
)

@Schema(name = "ConnectorAuthorizationResult")
data class ConnectorAuthorizationResult(
    @field:Schema(description = "Endereço para onde enviar o navegador, com o código ou o erro") val redirectUrl: String,
)

@RestController
@RequestMapping("/oauth/consent")
@Tag(name = "connectors")
@SecurityRequirement(name = "bearerAuth")
internal class OAuthConsentController(
    private val oauth: OAuthService,
    private val authentication: AuthenticationService,
) {

    @GetMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "previewConnectorAuthorization",
        summary = "Mostra quem pede acesso à conta e o que será liberado",
        description = "Valida o pedido de conexão (aplicativo registrado, redirectUri exato, PKCE S256). " +
            "INVALID_OAUTH_REQUEST quando algo não confere.",
    )
    fun preview(
        @AuthenticationPrincipal jwt: Jwt,
        @RequestParam clientId: String,
        @RequestParam redirectUri: String,
        @RequestParam responseType: String,
        @RequestParam codeChallenge: String,
        @RequestParam codeChallengeMethod: String,
        @RequestParam(required = false) state: String?,
    ): ConnectorAuthorizationPreview {
        ensureWebSession(jwt)
        val request = validate(ConnectorAuthorizationRequest(clientId, redirectUri, responseType, codeChallenge, codeChallengeMethod, state))
        return ConnectorAuthorizationPreview(
            request.clientName,
            request.redirectUri,
            URI(request.redirectUri).authority,
            PERMISSIONS,
        )
    }

    @PostMapping(produces = [MediaType.APPLICATION_JSON_VALUE])
    @Operation(
        operationId = "decideConnectorAuthorization",
        summary = "Autoriza ou recusa o aplicativo e devolve o endereço de retorno",
        description = "Só vale com a escolha explícita do usuário logado; ter sessão aberta não autoriza nada.",
    )
    fun decide(
        @AuthenticationPrincipal jwt: Jwt,
        @Valid @RequestBody decision: ConnectorAuthorizationDecision,
    ): ConnectorAuthorizationResult {
        ensureWebSession(jwt)
        val request = validate(decision.request!!)
        val url = if (decision.approve == true) {
            request.redirectUrl("code" to oauth.approve(request, jwt.userId))
        } else {
            request.redirectUrl("error" to "access_denied")
        }
        return ConnectorAuthorizationResult(url)
    }

    private fun ensureWebSession(jwt: Jwt) {
        val sessionId = jwt.getClaimAsString(SESSION_CLAIM)?.let(UUID::fromString)
        if (sessionId == null || authentication.isConnectorSession(sessionId)) {
            throw ApiException(ErrorCode.FORBIDDEN, "Uma conexão de aplicativo não pode autorizar outros aplicativos.")
        }
    }

    private fun validate(input: ConnectorAuthorizationRequest): AuthorizationRequest =
        try {
            oauth.validate(
                input.clientId,
                input.redirectUri,
                input.responseType,
                input.codeChallenge,
                input.codeChallengeMethod,
                input.state?.takeIf { it.isNotEmpty() },
            )
        } catch (ex: OAuthException) {
            throw ApiException(ErrorCode.INVALID_OAUTH_REQUEST, ex.description)
        }
}
