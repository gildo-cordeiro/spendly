import { useSearchParams } from 'react-router'

export const loginPath = '/entrar'
export const redirectParam = 'voltar'

/** Destino depois do login; só aceita caminhos internos, para o parâmetro não virar redirecionamento aberto. */
export function useRedirectTarget(): string {
  const [params] = useSearchParams()
  const target = params.get(redirectParam) ?? ''
  return target.startsWith('/') && !target.startsWith('//') && !target.startsWith('/\\') ? target : '/'
}
