import { ErrorCode } from '@spendly/api-client'
import { type FormEvent, useState } from 'react'
import { Link, useNavigate } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import type { RegistrationData } from '../../auth/authGateway'
import { loginPath } from '../../auth/redirect'
import { Alert, Button, Card, TextInput } from '../../components/app'
import { useDocumentTitle } from './useDocumentTitle'

type FieldName = keyof RegistrationData
type FieldErrors = Partial<Record<FieldName, string>>

const fieldNames: FieldName[] = ['name', 'email', 'password']
const accountCreatedNotice = 'Conta criada. Entre com seu e-mail e senha.'

export function RegisterPage() {
  useDocumentTitle('Criar conta')
  const session = useAuthSession()
  const navigate = useNavigate()
  const [formError, setFormError] = useState<string>()
  const [fieldErrors, setFieldErrors] = useState<FieldErrors>({})
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    const data: RegistrationData = {
      name: String(form.get('name')).trim(),
      email: String(form.get('email')).trim(),
      password: String(form.get('password')),
    }
    setSubmitting(true)
    setFormError(undefined)
    setFieldErrors({})
    try {
      await session.register(data)
    } catch (error) {
      setSubmitting(false)
      if (!(error instanceof ApiError)) {
        setFormError(failureMessages.server)
        return
      }
      const { failure } = error
      if (failure.kind === 'validation') {
        const errors: FieldErrors = {}
        for (const field of fieldNames) {
          const messages = failure.fieldErrors[field]
          if (messages?.length) errors[field] = messages.join(' ')
        }
        setFieldErrors(errors)
        setFormError(failure.formErrors.join(' ') || failure.message)
      } else if (failure.kind === 'request' && failure.code === ErrorCode.EmailAlreadyRegistered) {
        setFieldErrors({ email: failure.message })
      } else {
        setFormError(failure.message)
      }
      return
    }
    try {
      await session.signIn(data.email, data.password)
      navigate('/', { replace: true })
    } catch {
      navigate(loginPath, { replace: true, state: { notice: accountCreatedNotice } })
    }
  }

  return (
    <Card className="p-6 shadow-float sm:p-8">
      <form className="flex flex-col gap-5" onSubmit={handleSubmit}>
        <div className="flex flex-col gap-1.5">
          <h1 className="text-2xl font-bold tracking-tight">Criar conta</h1>
          <p className="text-sm text-muted-foreground">Comece a organizar suas finanças em menos de um minuto.</p>
        </div>
        {formError && (
          <Alert tone="error" role="alert">
            {formError}
          </Alert>
        )}
        <TextInput label="Nome" name="name" autoComplete="name" required maxLength={100} error={fieldErrors.name} />
        <TextInput
          label="E-mail"
          name="email"
          type="email"
          autoComplete="email"
          required
          maxLength={254}
          error={fieldErrors.email}
        />
        <TextInput
          label="Senha"
          name="password"
          type="password"
          autoComplete="new-password"
          required
          minLength={8}
          maxLength={72}
          hint="Mínimo de 8 caracteres."
          error={fieldErrors.password}
        />
        <Button type="submit" loading={submitting} fullWidth>
          Criar conta
        </Button>
        <p className="text-center text-sm text-muted-foreground">
          Já tem conta?{' '}
          <Link
            className="font-semibold text-primary-strong underline-offset-4 transition-colors hover:text-foreground hover:underline"
            to="/entrar"
          >
            Entrar
          </Link>
        </p>
      </form>
    </Card>
  )
}
