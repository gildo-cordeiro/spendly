package app.spendly.api.oauth

import app.spendly.api.error.ApiException
import app.spendly.api.error.ErrorCode
import io.swagger.v3.oas.annotations.Hidden
import org.springframework.http.CacheControl
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.stereotype.Controller
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.ResponseBody
import org.springframework.web.util.UriComponentsBuilder

@Hidden
@Controller
internal class OAuthController(private val oauth: OAuthService, private val properties: OAuthProperties) {

    @PostMapping("/oauth/register", consumes = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseBody
    fun register(@RequestBody body: Map<String, Any?>): ResponseEntity<Map<String, Any?>> {
        val uris = (body["redirect_uris"] as? List<*>)?.map { it as? String ?: throw invalidRedirect() }
        val client = oauth.register(body["client_name"] as? String, uris)
        val response = linkedMapOf(
            "client_id" to client.id.toString(),
            "client_name" to client.name,
            "redirect_uris" to client.redirectUris,
            "grant_types" to listOf("authorization_code", "refresh_token"),
            "response_types" to listOf("code"),
            "token_endpoint_auth_method" to "none",
        )
        return ResponseEntity.status(HttpStatus.CREATED).cacheControl(CacheControl.noStore()).body(response)
    }

    @GetMapping("/oauth/authorize", produces = [MediaType.TEXT_HTML_VALUE])
    @ResponseBody
    fun authorizeForm(
        @RequestParam params: Map<String, String>,
    ): ResponseEntity<String> {
        val request = validate(params)
        val consent = properties.consentUrl ?: return html(OAuthPages.login(request, null, null))
        val url = UriComponentsBuilder.fromUri(consent)
            .queryParam("clientId", request.clientId)
            .queryParam("redirectUri", request.redirectUri)
            .queryParam("responseType", "code")
            .queryParam("codeChallenge", request.codeChallenge)
            .queryParam("codeChallengeMethod", "S256")
            .apply { request.state?.let { queryParam("state", it) } }
            .encode().build().toUriString()
        return redirectTo(url)
    }

    @PostMapping("/oauth/authorize", consumes = [MediaType.APPLICATION_FORM_URLENCODED_VALUE])
    fun authorizeSubmit(
        @RequestParam params: Map<String, String>,
    ): ResponseEntity<String> {
        val request = validate(params)
        if (params["action"] == "deny") {
            return redirect(request, "error" to "access_denied")
        }
        val email = params["email"].orEmpty()
        return try {
            val code = oauth.approve(request, email, params["password"].orEmpty())
            redirect(request, "code" to code)
        } catch (ex: ApiException) {
            when (ex.code) {
                ErrorCode.INVALID_CREDENTIALS ->
                    html(OAuthPages.login(request, email, "E-mail ou senha incorretos."), HttpStatus.UNAUTHORIZED)
                ErrorCode.TOO_MANY_LOGIN_ATTEMPTS ->
                    html(OAuthPages.login(request, email, ex.message), HttpStatus.TOO_MANY_REQUESTS)
                else -> throw ex
            }
        }
    }

    @PostMapping("/oauth/token", consumes = [MediaType.APPLICATION_FORM_URLENCODED_VALUE])
    @ResponseBody
    fun token(@RequestParam params: Map<String, String>): ResponseEntity<Map<String, Any>> {
        val tokens = when (params["grant_type"]) {
            "authorization_code" ->
                oauth.exchange(params["client_id"], params["code"], params["redirect_uri"], params["code_verifier"])
            "refresh_token" -> oauth.refresh(params["client_id"], params["refresh_token"])
            else -> throw OAuthException("unsupported_grant_type", "grant_type não suportado.")
        }
        val body = linkedMapOf<String, Any>(
            "access_token" to tokens.accessToken,
            "token_type" to "Bearer",
            "expires_in" to tokens.expiresInSeconds,
            "refresh_token" to tokens.refreshToken,
        )
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(body)
    }

    @ExceptionHandler(OAuthException::class)
    fun handle(ex: OAuthException, request: jakarta.servlet.http.HttpServletRequest): ResponseEntity<Any> {
        val isPage = request.requestURI == "/oauth/authorize"
        if (isPage) {
            return ResponseEntity.status(ex.status).contentType(MediaType.TEXT_HTML)
                .cacheControl(CacheControl.noStore()).body(OAuthPages.error(ex.description))
        }
        return ResponseEntity.status(ex.status).cacheControl(CacheControl.noStore())
            .body(mapOf("error" to ex.error, "error_description" to ex.description))
    }

    private fun validate(params: Map<String, String>): AuthorizationRequest = oauth.validate(
        params["client_id"],
        params["redirect_uri"],
        params["response_type"],
        params["code_challenge"],
        params["code_challenge_method"],
        params["state"]?.takeIf { it.isNotEmpty() },
    )

    private fun redirect(request: AuthorizationRequest, vararg extra: Pair<String, String>): ResponseEntity<String> =
        redirectTo(request.redirectUrl(*extra))

    private fun redirectTo(url: String): ResponseEntity<String> =
        ResponseEntity.status(HttpStatus.FOUND).header(HttpHeaders.LOCATION, url).cacheControl(CacheControl.noStore()).build()

    private fun html(body: String, status: HttpStatus = HttpStatus.OK): ResponseEntity<String> =
        ResponseEntity.status(status).contentType(MediaType.TEXT_HTML).cacheControl(CacheControl.noStore()).body(body)

    private fun invalidRedirect() = OAuthException("invalid_redirect_uri", "redirect_uris deve ser uma lista de textos.")
}

@Hidden
@Controller
internal class OAuthMetadataController(private val properties: OAuthProperties) {

    @GetMapping("/.well-known/oauth-authorization-server", produces = [MediaType.APPLICATION_JSON_VALUE])
    @ResponseBody
    fun authorizationServer(): Map<String, Any> = mapOf(
        "issuer" to properties.url(""),
        "authorization_endpoint" to properties.url("/oauth/authorize"),
        "token_endpoint" to properties.url("/oauth/token"),
        "registration_endpoint" to properties.url("/oauth/register"),
        "response_types_supported" to listOf("code"),
        "grant_types_supported" to listOf("authorization_code", "refresh_token"),
        "code_challenge_methods_supported" to listOf("S256"),
        "token_endpoint_auth_methods_supported" to listOf("none"),
    )
}
