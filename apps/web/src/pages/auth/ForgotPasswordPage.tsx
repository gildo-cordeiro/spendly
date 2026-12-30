import { type FormEvent, useState } from 'react'
import { Link } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { Alert, Button, Card, TextInput } from '../../components/app'
import { useDocumentTitle } from './useDocumentTitle'

export function ForgotPasswordPage() {
  useDocumentTitle('Esqueci minha senha')
  const session = useAuthSession()
  const [error, setError] = useState<string>()
  const [sent, setSent] = useState(false)
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    setSubmitting(true)
    setError(undefined)
    setSent(false)
    try {
      await session.requestPasswordReset(String(form.get('email')).trim())
      setSent(true)
    } catch (failure) {
      setError(failure instanceof ApiError ? failure.message : failureMessages.server)
    }
    setSubmitting(false)
  }

  return (
    <Card className="p-6 shadow-float sm:p-8">
      <form className="flex flex-col gap-5" onSubmit={handleSubmit}>
        <div className="flex flex-col gap-1.5">
          <h1 className="text-2xl font-bold tracking-tight">Esqueci minha senha</h1>
          <p className="text-sm text-muted-foreground">
            Informe o e-mail da conta e enviaremos um link para criar uma nova senha.
          </p>
        </div>
        {sent && (
          <Alert tone="success" role="status">
            Se houver uma conta com esse e-mail, o link para criar uma nova senha já está a caminho.
          </Alert>
        )}
        {error && (
          <Alert tone="error" role="alert">
            {error}
          </Alert>
        )}
        <TextInput label="E-mail" name="email" type="email" autoComplete="email" required maxLength={254} />
        <Button type="submit" loading={submitting} fullWidth>
          {sent ? 'Enviar de novo' : 'Enviar link'}
        </Button>
        <p className="text-center text-sm text-muted-foreground">
          <Link
            className="font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
            to="/entrar"
          >
            Voltar para o login
          </Link>
        </p>
      </form>
    </Card>
  )
}
