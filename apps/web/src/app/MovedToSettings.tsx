import { Navigate, useSearchParams } from 'react-router'

/** Conta compartilhada e Acerto de contas agora são a aba Casal de Configurações; links antigos continuam valendo. */
export function MovedToSettings() {
  const [params] = useSearchParams()
  const next = new URLSearchParams(params)
  next.set('aba', 'casal')
  return <Navigate to={{ pathname: '/configuracoes', search: `?${next}` }} replace />
}
