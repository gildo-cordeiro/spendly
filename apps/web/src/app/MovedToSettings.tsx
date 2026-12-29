import { Navigate, useSearchParams } from 'react-router'

/** Redireciona as rotas antigas para a aba Casal, para links de convite e avisos continuarem valendo. */
export function MovedToSettings() {
  const [params] = useSearchParams()
  const next = new URLSearchParams(params)
  next.set('aba', 'casal')
  return <Navigate to={{ pathname: '/configuracoes', search: `?${next}` }} replace />
}
