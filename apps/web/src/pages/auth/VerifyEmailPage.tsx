import { useEffect, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { Alert, Card } from '../../components/app'
import { useDocumentTitle } from './useDocumentTitle'

type Outcome = { status: 'confirming' } | { status: 'confirmed' } | { status: 'failed'; message: string }

const missingTokenMessage = 'O link de verificação está incompleto. Abra de novo o link do e-mail.'

export function VerifyEmailPage() {
  useDocumentTitle('Confirmar e-mail')
  const session = useAuthSession()
  const [params] = useSearchParams()
  const token = params.get('token') ?? ''
  const [outcome, setOutcome] = useState<Outcome>({ status: 'confirming' })
  const confirmedToken = useRef<string>(undefined)

  useEffect(() => {
    if (!token || confirmedToken.current === token) return
    confirmedToken.current = token
    session.confirmEmail(token).then(
      () => setOutcome({ status: 'confirmed' }),
      (error: unknown) =>
        setOutcome({
          status: 'failed',
          message: error instanceof ApiError ? error.message : failureMessages.server,
        }),
    )
  }, [session, token])

  const shown: Outcome = token ? outcome : { status: 'failed', message: missingTokenMessage }

  return (
    <Card className="p-6 shadow-float sm:p-8">
      <div className="flex flex-col gap-5">
        <h1 className="text-2xl font-bold tracking-tight">Confirmar e-mail</h1>
        {shown.status === 'confirming' && (
          <p className="text-sm text-muted-foreground" role="status">
            Confirmando seu e-mail…
          </p>
        )}
        {shown.status === 'confirmed' && (
          <Alert tone="success" role="status">
            E-mail confirmado. Tudo certo com a sua conta.
          </Alert>
        )}
        {shown.status === 'failed' && (
          <Alert tone="error" role="alert">
            {shown.message}
          </Alert>
        )}
        <p className="text-center text-sm text-muted-foreground">
          <Link
            className="font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
            to="/"
          >
            Ir para o Spendly
          </Link>
        </p>
      </div>
    </Card>
  )
}
