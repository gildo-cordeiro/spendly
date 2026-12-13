import { ErrorCode } from '@spendly/api-client'
import { type FormEvent, useState } from 'react'
import { Link, useNavigate } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import type { RegistrationData } from '../../auth/authGateway'
import { loginPath } from '../../auth/redirect'
import { Button, Card, TextInput } from '../../components/ui'
import styles from './authForm.module.css'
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
    <Card>
      <form className={styles.form} onSubmit={handleSubmit}>
        <h1 className={styles.title}>Criar conta</h1>
        {formError && (
          <p className={styles.alert} role="alert">
            {formError}
          </p>
        )}
        <TextInput
          label="Nome"
          name="name"
          autoComplete="name"
          required
          maxLength={100}
          error={fieldErrors.name}
        />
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
        <p className={styles.footer}>
          Já tem conta?{' '}
          <Link className={styles.link} to="/entrar">
            Entrar
          </Link>
        </p>
      </form>
    </Card>
  )
}
