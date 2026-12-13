import { useEffect, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { Card } from '../../components/ui'
import styles from './authForm.module.css'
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
    <Card>
      <div className={styles.form}>
        <h1 className={styles.title}>Confirmar e-mail</h1>
        {shown.status === 'confirming' && <p role="status">Confirmando seu e-mail…</p>}
        {shown.status === 'confirmed' && (
          <p className={styles.success} role="status">
            E-mail confirmado. Tudo certo com a sua conta.
          </p>
        )}
        {shown.status === 'failed' && (
          <p className={styles.alert} role="alert">
            {shown.message}
          </p>
        )}
        <p className={styles.footer}>
          <Link className={styles.link} to="/">
            Ir para o Spendly
          </Link>
        </p>
      </div>
    </Card>
  )
}
