package app.spendly.api.config

import app.spendly.api.auth.token.MCP_SCOPE
import app.spendly.api.auth.token.SCOPE_CLAIM
import jakarta.servlet.FilterChain
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse
import org.springframework.security.access.AccessDeniedException
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.jwt.Jwt
import org.springframework.security.oauth2.server.resource.InvalidBearerTokenException
import org.springframework.security.web.AuthenticationEntryPoint
import org.springframework.security.web.access.AccessDeniedHandler
import org.springframework.web.filter.OncePerRequestFilter

internal const val MCP_PATH = "/mcp"

/**
 * Token do conector (escopo `mcp`) só serve no `/mcp`, e o `/mcp` só aceita token do conector. Assim um token
 * vazado do Claude não alcança senha, sessões nem convites, e um token do app não abre o MCP.
 */
internal class ConnectorScopeFilter(
    private val entryPoint: AuthenticationEntryPoint,
    private val accessDenied: AccessDeniedHandler,
) : OncePerRequestFilter() {

    override fun doFilterInternal(request: HttpServletRequest, response: HttpServletResponse, chain: FilterChain) {
        val jwt = SecurityContextHolder.getContext().authentication?.principal as? Jwt
        if (jwt != null) {
            val connectorToken = jwt.getClaimAsString(SCOPE_CLAIM)?.split(' ')?.contains(MCP_SCOPE) == true
            val mcpRequest = request.requestURI.trimEnd('/') == MCP_PATH
            if (mcpRequest && !connectorToken) {
                entryPoint.commence(request, response, InvalidBearerTokenException("Token sem o escopo mcp."))
                return
            }
            if (!mcpRequest && connectorToken) {
                accessDenied.handle(request, response, AccessDeniedException("Token do conector só vale no /mcp."))
                return
            }
        }
        chain.doFilter(request, response)
    }
}
