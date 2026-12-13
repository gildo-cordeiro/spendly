import { FetchError, ResponseError } from '@spendly/api-client'
import { describe, expect, it } from 'vitest'
import { callApi, toFailure } from './apiClient'
import { ApiError } from './apiFailure'

function responseError(status: number, body: unknown) {
  const text = typeof body === 'string' ? body : JSON.stringify(body)
  return new ResponseError(
    new Response(text, { status, headers: { 'Content-Type': 'application/problem+json' } }),
  )
}

describe('toFailure', () => {
  it('traduz validação com erros por campo e do formulário', async () => {
    const failure = await toFailure(
      responseError(400, {
        type: 'urn:spendly:problem:validation-failed',
        title: 'Dados inválidos',
        status: 400,
        detail: 'Um ou mais campos estão inválidos.',
        code: 'VALIDATION_FAILED',
        errors: [
          { field: 'description', message: 'não deve estar em branco' },
          { field: 'description', message: 'tamanho máximo 120' },
          { message: 'período inválido' },
        ],
      }),
    )

    expect(failure).toEqual({
      kind: 'validation',
      message: 'Um ou mais campos estão inválidos.',
      fieldErrors: { description: ['não deve estar em branco', 'tamanho máximo 120'] },
      formErrors: ['período inválido'],
    })
  })

  it('mantém code e detalhe de erros de negócio', async () => {
    const failure = await toFailure(
      responseError(404, {
        type: 'urn:spendly:problem:not-found',
        title: 'Não encontrado',
        status: 404,
        detail: 'Despesa não encontrada.',
        code: 'NOT_FOUND',
      }),
    )

    expect(failure).toEqual({ kind: 'request', message: 'Despesa não encontrada.', code: 'NOT_FOUND' })
  })

  it('code desconhecido mantém o detalhe da API', async () => {
    const failure = await toFailure(
      responseError(409, { status: 409, title: 'Novo', detail: 'Explicação da API.', code: 'CODIGO_NOVO' }),
    )

    expect(failure).toEqual({ kind: 'request', message: 'Explicação da API.', code: undefined })
  })

  it('usa o detalhe da API em 401 e 403', async () => {
    expect(await toFailure(responseError(401, { detail: 'E-mail ou senha incorretos.' }))).toEqual({
      kind: 'unauthorized',
      message: 'E-mail ou senha incorretos.',
    })
    expect(await toFailure(responseError(403, { detail: 'Só o titular pode remover.' }))).toEqual({
      kind: 'forbidden',
      message: 'Só o titular pode remover.',
    })
  })

  it('400 sem code cai em request com a mensagem padrão', async () => {
    expect(await toFailure(responseError(400, 'texto'))).toEqual({
      kind: 'request',
      message: 'Não foi possível concluir a operação. Tente de novo.',
      code: undefined,
    })
  })

  it('erro inesperado vira server', async () => {
    expect((await toFailure(new TypeError('boom'))).kind).toBe('server')
  })

  it('distingue 401, 403, servidor e rede', async () => {
    expect((await toFailure(responseError(401, {}))).kind).toBe('unauthorized')
    expect((await toFailure(responseError(403, {}))).kind).toBe('forbidden')
    expect((await toFailure(responseError(500, 'stack trace'))).kind).toBe('server')
    expect((await toFailure(new FetchError(new TypeError('Failed to fetch')))).kind).toBe('network')
  })
})

describe('callApi', () => {
  it('devolve o resultado da chamada', async () => {
    await expect(callApi(() => Promise.resolve(42))).resolves.toBe(42)
  })

  it('lança ApiError com a falha traduzida', async () => {
    const result = callApi(() => Promise.reject(responseError(401, {})))

    await expect(result).rejects.toBeInstanceOf(ApiError)
    await expect(result).rejects.toMatchObject({ failure: { kind: 'unauthorized' } })
  })
})
