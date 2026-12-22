package app.spendly.api.oauth

import org.springframework.web.util.HtmlUtils

internal object OAuthPages {

    fun login(request: AuthorizationRequest, email: String?, error: String?): String {
        val hidden = listOf(
            "client_id" to request.clientId.toString(),
            "redirect_uri" to request.redirectUri,
            "response_type" to "code",
            "code_challenge" to request.codeChallenge,
            "code_challenge_method" to "S256",
            "state" to request.state.orEmpty(),
        ).joinToString("\n") { (name, value) -> """<input type="hidden" name="$name" value="${esc(value)}">""" }
        val errorBlock = error?.let { """<p class="erro" role="alert">${esc(it)}</p>""" }.orEmpty()
        return page(
            "Conectar ao Spendly",
            """
            <h1>Conectar ao Spendly</h1>
            <p><strong>${esc(request.clientName)}</strong> (retorno para <strong>${esc(java.net.URI(request.redirectUri).authority)}</strong>) quer lançar e consultar despesas e receitas na sua conta.
            Você pode desconectar quando quiser, na lista de sessões do Spendly.</p>
            $errorBlock
            <form method="post" action="/oauth/authorize">
              $hidden
              <label>E-mail <input type="email" name="email" value="${esc(email.orEmpty())}" required autocomplete="username"></label>
              <label>Senha <input type="password" name="password" required autocomplete="current-password"></label>
              <button type="submit" name="action" value="approve">Entrar e permitir</button>
              <button type="submit" name="action" value="deny" formnovalidate class="secundario">Cancelar</button>
            </form>
            """.trimIndent(),
        )
    }

    fun error(message: String): String =
        page("Não foi possível conectar", "<h1>Não foi possível conectar</h1><p>${esc(message)}</p>")

    private fun esc(value: String) = HtmlUtils.htmlEscape(value)

    private fun page(title: String, body: String) = """
        <!doctype html>
        <html lang="pt-BR">
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="referrer" content="no-referrer">
        <title>${esc(title)}</title>
        <style>
          :root { --marca: #5275D8; --texto: #202A44; }
          body { font-family: system-ui, sans-serif; color: var(--texto); max-width: 26rem; margin: 3rem auto; padding: 0 1rem; }
          label { display: block; margin: 1rem 0 .25rem; }
          input[type=email], input[type=password] { width: 100%; padding: .6rem; box-sizing: border-box; font-size: 1rem; }
          button { margin-top: 1.25rem; width: 100%; padding: .75rem; font-size: 1rem; border: 0; border-radius: .5rem; color: #fff; background: var(--marca); }
          button.secundario { background: none; color: var(--texto); margin-top: .5rem; }
          .erro { color: #b3261e; }
        </style>
        </head>
        <body>
        $body
        </body>
        </html>
    """.trimIndent()
}
