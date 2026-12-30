import type { ConnectorAuthorizationPreview, ConnectorAuthorizationRequest } from '@spendly/api-client'
import { Check, ShieldCheck } from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import { Alert, Button, Card } from '../../components/app'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { toFailure } from '../expenses/useApiResource'
import { useConnectorGateway } from './connectorGateway'

function requestFrom(params: URLSearchParams): ConnectorAuthorizationRequest | undefined {
  const clientId = params.get('clientId')
  const redirectUri = params.get('redirectUri')
  const responseType = params.get('responseType')
  const codeChallenge = params.get('codeChallenge')
  const codeChallengeMethod = params.get('codeChallengeMethod')
  if (!clientId || !redirectUri || !responseType || !codeChallenge || !codeChallengeMethod) return undefined
  return { clientId, redirectUri, responseType, codeChallenge, codeChallengeMethod, state: params.get('state') ?? undefined }
}

function isSafeDestination(url: string, host: string): boolean {
  try {
    const parsed = new URL(url)
    return (parsed.protocol === 'https:' || parsed.hostname === 'localhost') && parsed.host === host
  } catch {
    return false
  }
}

const invalidRequest = 'Este pedido de conexão está incompleto. Volte ao aplicativo e tente conectar de novo.'

export function AuthorizeConnectorPage() {
  useDocumentTitle('Conectar aplicativo')
  const gateway = useConnectorGateway()
  const [params] = useSearchParams()
  const request = useMemo(() => requestFrom(params), [params])
  const [preview, setPreview] = useState<ConnectorAuthorizationPreview>()
  const [error, setError] = useState<string | undefined>(request ? undefined : invalidRequest)
  const [busy, setBusy] = useState<'approve' | 'deny'>()

  useEffect(() => {
    if (!request) return
    let current = true
    gateway
      .preview(request)
      .then((found) => current && setPreview(found))
      .catch((failure: unknown) => current && setError(toFailure(failure).message))
    return () => {
      current = false
    }
  }, [gateway, request])

  async function answer(approve: boolean) {
    if (!request || !preview) return
    setBusy(approve ? 'approve' : 'deny')
    setError(undefined)
    try {
      const destination = await gateway.decide(request, approve)
      if (!isSafeDestination(destination, preview.redirectHost)) {
        setError('A resposta do servidor não bate com o endereço mostrado. Nada foi enviado ao aplicativo.')
        setBusy(undefined)
        return
      }
      window.location.assign(destination)
    } catch (failure) {
      setError(toFailure(failure).message)
      setBusy(undefined)
    }
  }

  return (
    <Card className="p-6 shadow-float sm:p-8">
      <div className="flex flex-col gap-5">
        <div className="flex flex-col gap-1.5">
          <h1 className="text-2xl font-bold tracking-tight">Conectar aplicativo</h1>
          <p className="text-sm text-muted-foreground">Confira quem está pedindo acesso à sua conta do Spendly.</p>
        </div>
        {error && (
          <Alert tone="error" role="alert">
            {error}
          </Alert>
        )}
        {!preview && !error && (
          <p className="text-sm text-muted-foreground" role="status">
            Carregando pedido…
          </p>
        )}
        {preview && (
          <>
            <p className="text-sm">
              <strong>{preview.clientName}</strong> quer acessar a sua conta. O nome é informado pelo próprio aplicativo
              e não é verificado.
            </p>
            <p className="flex items-start gap-2 text-sm">
              <ShieldCheck className="mt-0.5 size-4 shrink-0 text-primary" aria-hidden="true" />
              <span>
                Depois da sua resposta, o navegador volta para <strong>{preview.redirectHost}</strong>. Só autorize se
                você começou essa conexão agora.
              </span>
            </p>
            <ul className="flex flex-col gap-2" aria-label="O que será liberado">
              {preview.permissions.map((permission) => (
                <li key={permission} className="flex items-start gap-2 text-sm">
                  <Check className="mt-0.5 size-4 shrink-0 text-primary" aria-hidden="true" />
                  {permission}
                </li>
              ))}
            </ul>
            <p className="text-sm text-muted-foreground">
              Você desconecta quando quiser, encerrando a sessão do aplicativo no Spendly.
            </p>
            <div className="flex flex-wrap gap-3">
              <Button loading={busy === 'approve'} disabled={busy !== undefined} onClick={() => void answer(true)}>
                Autorizar
              </Button>
              <Button
                variant="secondary"
                loading={busy === 'deny'}
                disabled={busy !== undefined}
                onClick={() => void answer(false)}
              >
                Recusar
              </Button>
            </div>
          </>
        )}
        {error && !preview && (
          <Link className="text-sm font-medium text-primary hover:underline" to="/">
            Ir para o Spendly
          </Link>
        )}
      </div>
    </Card>
  )
}
