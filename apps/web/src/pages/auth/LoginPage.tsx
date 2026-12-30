import { type FormEvent, useState } from 'react'
import { Link, useLocation, useNavigate } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { useRedirectTarget } from '../../auth/redirect'
import { Alert, Button, Card, TextInput } from '../../components/app'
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
    <Card className="p-6 shadow-float sm:p-8">
      <form className="flex flex-col gap-5" onSubmit={handleSubmit}>
        <div className="flex flex-col gap-1.5">
          <h1 className="text-2xl font-bold tracking-tight">Entrar</h1>
          <p className="text-sm text-muted-foreground">Que bom te ver de novo. Entre para acompanhar o seu mês.</p>
        </div>
        {notice && !error && <Alert role="status">{notice}</Alert>}
        {error && (
          <Alert tone="error" role="alert">
            {error}
          </Alert>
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
        <Link
          className="self-end text-sm font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
          to="/esqueci-minha-senha"
        >
          Esqueci minha senha
        </Link>
        <Button type="submit" loading={submitting} fullWidth>
          Entrar
        </Button>
        <p className="text-center text-sm text-muted-foreground">
          Ainda não tem conta?{' '}
          <Link
            className="font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
            to="/cadastro"
          >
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
