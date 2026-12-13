import {
  type ApiProblem,
  ApiProblemFromJSON,
  Configuration,
  ErrorCode,
  FetchError,
  instanceOfErrorCode,
  ResponseError,
} from '@spendly/api-client'
import { ApiError, type ApiFailure, failureMessages } from './apiFailure'

const defaultBaseUrl = 'http://localhost:8080'

/** Configuração compartilhada pelas classes de API geradas (`new XxxApi(apiConfiguration)`). */
export const apiConfiguration = new Configuration({
  basePath: import.meta.env.VITE_API_BASE_URL || defaultBaseUrl,
})

/** Executa uma chamada do cliente gerado e lança {@link ApiError} em qualquer falha. */
export async function callApi<T>(request: () => Promise<T>): Promise<T> {
  try {
    return await request()
  } catch (error) {
    throw new ApiError(await toFailure(error))
  }
}

export async function toFailure(error: unknown): Promise<ApiFailure> {
  if (error instanceof FetchError) {
    return { kind: 'network', message: failureMessages.network }
  }
  if (!(error instanceof ResponseError)) {
    return { kind: 'server', message: failureMessages.server }
  }

  const { status } = error.response
  if (status >= 500) {
    return { kind: 'server', message: failureMessages.server }
  }

  const body = await readJson(error.response)
  const detail = readDetail(body)
  if (status === 401) {
    return { kind: 'unauthorized', message: detail ?? failureMessages.unauthorized }
  }
  if (status === 403) {
    return { kind: 'forbidden', message: detail ?? failureMessages.forbidden }
  }

  const problem = toProblem(body)
  const message = detail ?? failureMessages.request
  if (problem?.code === ErrorCode.ValidationFailed) {
    const fieldErrors: Partial<Record<string, string[]>> = {}
    const formErrors: string[] = []
    for (const violation of problem.errors ?? []) {
      if (violation.field === undefined) {
        formErrors.push(violation.message)
      } else {
        ;(fieldErrors[violation.field] ??= []).push(violation.message)
      }
    }
    return { kind: 'validation', message, fieldErrors, formErrors }
  }
  return { kind: 'request', message, code: problem?.code }
}

async function readJson(response: Response): Promise<unknown> {
  try {
    return await response.json()
  } catch {
    return undefined
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
}

function readDetail(body: unknown): string | undefined {
  return isRecord(body) && typeof body.detail === 'string' ? body.detail : undefined
}

function toProblem(body: unknown): ApiProblem | undefined {
  // Um code novo na API, ainda desconhecido por esta versão da web, é tratado como sem code.
  if (!isRecord(body) || !instanceOfErrorCode(body.code)) {
    return undefined
  }
  return ApiProblemFromJSON(body)
}
