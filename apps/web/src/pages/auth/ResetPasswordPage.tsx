import { ErrorCode } from '@spendly/api-client'
import { type FormEvent, useState } from 'react'
import { Link, useNavigate, useSearchParams } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import { loginPath } from '../../auth/redirect'
import { Alert, Button, Card, TextInput } from '../../components/app'
import { useDocumentTitle } from './useDocumentTitle'

const passwordChangedNotice = 'Senha alterada. Entre com a nova senha.'
const missingTokenMessage = 'O link de redefinição está incompleto. Abra de novo o link do e-mail.'

export function ResetPasswordPage() {
  useDocumentTitle('Redefinir senha')
  const session = useAuthSession()
  const navigate = useNavigate()
  const [params] = useSearchParams()
  const token = params.get('token') ?? ''
  const [error, setError] = useState<string>()
  const [fieldError, setFieldError] = useState<string>()
  const [expired, setExpired] = useState(false)
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    setSubmitting(true)
    setError(undefined)
    setFieldError(undefined)
    setExpired(false)
    try {
      await session.confirmPasswordReset(token, String(form.get('newPassword')))
      navigate(loginPath, { replace: true, state: { notice: passwordChangedNotice } })
    } catch (failure) {
      setSubmitting(false)
      if (!(failure instanceof ApiError)) {
        setError(failureMessages.server)
      } else if (failure.failure.kind === 'validation') {
        setFieldError(failure.failure.fieldErrors.newPassword?.join(' ') ?? failure.message)
      } else {
        setExpired(failure.failure.kind === 'request' && failure.failure.code === ErrorCode.InvalidPasswordResetToken)
        setError(failure.message)
      }
    }
  }

  if (!token) {
    return (
      <Card className="p-6 shadow-float sm:p-8">
        <div className="flex flex-col gap-5">
          <h1 className="text-2xl font-bold tracking-tight">Redefinir senha</h1>
          <Alert tone="error" role="alert">
            {missingTokenMessage}
          </Alert>
          <RequestAnotherLink />
        </div>
      </Card>
    )
  }

  return (
    <Card className="p-6 shadow-float sm:p-8">
      <form className="flex flex-col gap-5" onSubmit={handleSubmit}>
        <div className="flex flex-col gap-1.5">
          <h1 className="text-2xl font-bold tracking-tight">Redefinir senha</h1>
          <p className="text-sm text-muted-foreground">Escolha a nova senha da sua conta.</p>
        </div>
        {error && (
          <Alert tone="error" role="alert">
            {error}
          </Alert>
        )}
        <TextInput
          label="Nova senha"
          name="newPassword"
          type="password"
          autoComplete="new-password"
          required
          minLength={8}
          maxLength={72}
          hint="Mínimo de 8 caracteres."
          error={fieldError}
        />
        <Button type="submit" loading={submitting} fullWidth>
          Salvar nova senha
        </Button>
        {expired && <RequestAnotherLink />}
      </form>
    </Card>
  )
}

function RequestAnotherLink() {
  return (
    <p className="text-center text-sm text-muted-foreground">
      <Link
        className="font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
        to="/esqueci-minha-senha"
      >
        Pedir um novo link
      </Link>
    </p>
  )
}
