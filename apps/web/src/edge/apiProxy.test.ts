// @vitest-environment node
import { afterEach, describe, expect, it, vi } from 'vitest'
import { proxyToApi } from './apiProxy'

afterEach(() => {
  vi.unstubAllGlobals()
})

describe('proxyToApi', () => {
  it('repassa método, caminho, consulta, corpo e cookies para a API e devolve o Set-Cookie', async () => {
    const fetchMock = vi.fn(async (_request: Request) =>
      new Response('{}', { status: 200, headers: { 'Set-Cookie': 'spendly_refresh=novo; Path=/v1/auth/web' } }),
    )
    vi.stubGlobal('fetch', fetchMock)
    const request = new Request('https://web.example/v1/auth/web/login?x=1', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Cookie: 'spendly_refresh=antigo' },
      body: '{"email":"a@b.c"}',
    })

    const response = await proxyToApi({ request, env: { API_ORIGIN: 'https://api.example' } })

    const sent = fetchMock.mock.calls[0][0]
    expect(sent.url).toBe('https://api.example/v1/auth/web/login?x=1')
    expect(sent.method).toBe('POST')
    expect(sent.headers.get('Cookie')).toBe('spendly_refresh=antigo')
    expect(sent.headers.get('X-Forwarded-Host')).toBe('web.example')
    expect(await sent.text()).toBe('{"email":"a@b.c"}')
    expect(response.headers.get('Set-Cookie')).toContain('spendly_refresh=novo')
  })

  it('repassa o IP do navegador com o segredo e descarta cabeçalhos de IP enviados pelo cliente', async () => {
    const fetchMock = vi.fn(async (_request: Request) => new Response('{}'))
    vi.stubGlobal('fetch', fetchMock)
    const request = new Request('https://web.example/v1/auth/web/login', {
      method: 'POST',
      headers: { 'CF-Connecting-IP': '198.51.100.9', 'X-Spendly-Client-IP': '1.2.3.4', 'X-Spendly-Proxy-Secret': 'forjado' },
    })

    await proxyToApi({ request, env: { API_ORIGIN: 'https://api.example', PROXY_SECRET: 'segredo' } })

    const sent = fetchMock.mock.calls[0][0]
    expect(sent.headers.get('X-Spendly-Client-IP')).toBe('198.51.100.9')
    expect(sent.headers.get('X-Spendly-Proxy-Secret')).toBe('segredo')
  })

  it('sem segredo configurado não manda IP nem segredo, mesmo que o cliente envie', async () => {
    const fetchMock = vi.fn(async (_request: Request) => new Response('{}'))
    vi.stubGlobal('fetch', fetchMock)
    const request = new Request('https://web.example/v1/auth/web/login', {
      method: 'POST',
      headers: { 'CF-Connecting-IP': '198.51.100.9', 'X-Spendly-Client-IP': '1.2.3.4', 'X-Spendly-Proxy-Secret': 'forjado' },
    })

    await proxyToApi({ request, env: { API_ORIGIN: 'https://api.example' } })

    const sent = fetchMock.mock.calls[0][0]
    expect(sent.headers.get('X-Spendly-Client-IP')).toBeNull()
    expect(sent.headers.get('X-Spendly-Proxy-Secret')).toBeNull()
  })

  it('responde 502 quando a API não responde', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => Promise.reject(new TypeError('connection refused'))))

    const response = await proxyToApi({
      request: new Request('https://web.example/v1/account'),
      env: { API_ORIGIN: 'https://api.example' },
    })

    expect(response.status).toBe(502)
    expect(response.headers.get('Content-Type')).toBe('application/problem+json')
  })

  it('responde 503 quando a origem da API não foi configurada', async () => {
    const response = await proxyToApi({ request: new Request('https://web.example/v1/account'), env: {} })

    expect(response.status).toBe(503)
  })
})
