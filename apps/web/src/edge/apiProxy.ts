export type ProxyEnv = {
  API_ORIGIN?: string
}

type ProxyContext = {
  request: Request
  env: ProxyEnv
}

export async function proxyToApi({ request, env }: ProxyContext): Promise<Response> {
  if (!env.API_ORIGIN) {
    return Response.json(
      { title: 'API não configurada', status: 503, detail: 'API_ORIGIN não definida no Cloudflare Pages.' },
      { status: 503, headers: { 'Content-Type': 'application/problem+json' } },
    )
  }
  const incoming = new URL(request.url)
  const target = new URL(incoming.pathname + incoming.search, env.API_ORIGIN)
  const upstream = new Request(target, request)
  upstream.headers.set('X-Forwarded-Host', incoming.host)
  upstream.headers.set('X-Forwarded-Proto', incoming.protocol.replace(':', ''))
  return fetch(upstream)
}
