import { type FormEvent, useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { useRedirectTarget } from '../../auth/redirect'
import { Button, Card, TextInput } from '../../components/ui'
import styles from './authForm.module.css'
import { useDocumentTitle } from './useDocumentTitle'

export function LoginPage() {
  useDocumentTitle('Entrar')
  const session = useAuthSession()
  const navigate = useNavigate()
  const destination = useRedirectTarget()
  const location = useLocation()
  const notice = readNotice(location.state)
  const [error, setError] = useState<string>()
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    setSubmitting(true)
    setError(undefined)
    try {
      await session.signIn(String(form.get('email')), String(form.get('password')))
      navigate(destination, { replace: true })
    } catch (failure) {
      setError(failure instanceof ApiError ? failure.message : failureMessages.server)
      setSubmitting(false)
    }
  }

  return (
    <Card>
      <form className={styles.form} onSubmit={handleSubmit}>
        <h1 className={styles.title}>Entrar</h1>
        {notice && !error && (
          <p className={styles.notice} role="status">
            {notice}
          </p>
        )}
        {error && (
          <p className={styles.alert} role="alert">
            {error}
          </p>
        )}
        <TextInput label="E-mail" name="email" type="email" autoComplete="email" required maxLength={254} />
        <TextInput
          label="Senha"
          name="password"
          type="password"
          autoComplete="current-password"
          required
          maxLength={200}
        />
        <Button type="submit" loading={submitting} fullWidth>
          Entrar
        </Button>
        <p className={styles.footer}>
          Ainda não tem conta?{' '}
          <Link className={styles.link} to="/cadastro">
            Criar conta
          </Link>
        </p>
      </form>
    </Card>
  )
}

function readNotice(state: unknown): string | undefined {
  if (typeof state !== 'object' || state === null || !('notice' in state)) return undefined
  return typeof state.notice === 'string' ? state.notice : undefined
}
