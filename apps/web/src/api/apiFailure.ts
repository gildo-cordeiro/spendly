import type { ErrorCode } from '@spendly/api-client'

/** Falha de uma chamada à API, já traduzida para o que a interface precisa exibir. */
export type ApiFailure =
  | { kind: 'network'; message: string }
  | { kind: 'unauthorized'; message: string }
  | { kind: 'forbidden'; message: string }
  | {
      kind: 'validation'
      message: string
      fieldErrors: Partial<Record<string, string[]>>
      formErrors: string[]
    }
  | { kind: 'request'; message: string; code: ErrorCode | undefined }
  | { kind: 'server'; message: string }

export class ApiError extends Error {
  readonly failure: ApiFailure

  constructor(failure: ApiFailure) {
    super(failure.message)
    this.name = 'ApiError'
    this.failure = failure
  }
}

export const failureMessages = {
  network: 'Sem conexão com o servidor. Verifique sua internet e tente de novo.',
  unauthorized: 'Sua sessão expirou. Entre de novo.',
  forbidden: 'Você não tem permissão para esta operação.',
  request: 'Não foi possível concluir a operação. Tente de novo.',
  server: 'Algo deu errado do nosso lado. Tente novamente mais tarde.',
} as const
