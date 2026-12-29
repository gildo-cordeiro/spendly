export type ProxyEnv = {
  API_ORIGIN?: string
  PROXY_SECRET?: string
}

type ProxyContext = {
  request: Request
  env: ProxyEnv
}

export async function proxyToApi({ request, env }: ProxyContext): Promise<Response> {
  if (!env.API_ORIGIN) {
    return problem(503, 'API não configurada', 'API_ORIGIN não definida no Cloudflare Pages.')
  }
  const incoming = new URL(request.url)
  const target = new URL(incoming.pathname + incoming.search, env.API_ORIGIN)
  const upstream = new Request(target, request)
  upstream.headers.set('X-Forwarded-Host', incoming.host)
  upstream.headers.set('X-Forwarded-Proto', incoming.protocol.replace(':', ''))
  upstream.headers.delete('X-Spendly-Client-IP')
  upstream.headers.delete('X-Spendly-Proxy-Secret')
  const clientIp = request.headers.get('CF-Connecting-IP')
  if (env.PROXY_SECRET && clientIp) {
    upstream.headers.set('X-Spendly-Client-IP', clientIp)
    upstream.headers.set('X-Spendly-Proxy-Secret', env.PROXY_SECRET)
  }
  try {
    return await fetch(upstream)
  } catch {
    return problem(502, 'API indisponível', 'Não foi possível falar com a API agora.')
  }
}

function problem(status: number, title: string, detail: string): Response {
  return Response.json(
    { title, status, detail },
    { status, headers: { 'Content-Type': 'application/problem+json' } },
  )
}
