import type { InvitationPreview } from '@spendly/api-client'
import { Eye, Lock, LogOut, Users } from 'lucide-react'
import { type FormEvent, useState } from 'react'
import { useNavigate, useSearchParams } from 'react-router'
import { Alert, Button, Card, TextInput } from '../../components/app'
import { formatDate } from '../../lib/dates'
import { useProfile } from '../../profile/profileContext'
import { PageHeader } from '../PageHeader'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { toFailure } from '../expenses/useApiResource'
import { useSharedAccountGateway } from './sharedAccountGateway'

const changes = [
  { icon: Users, text: 'Aparece o seletor Pessoal / Casal no menu.' },
  { icon: Eye, text: 'Vocês dois veem e editam as despesas, receitas e o orçamento do casal.' },
  { icon: Lock, text: 'Seus registros pessoais continuam só seus.' },
  { icon: LogOut, text: 'Você pode sair quando quiser. O que foi registrado no casal fica com quem permanece.' },
]

function tokenFrom(input: string): string {
  const text = input.trim()
  try {
    return new URL(text).searchParams.get('token') || text
  } catch {
    return text
  }
}

export function AcceptInvitationPage() {
  useDocumentTitle('Convite do casal')
  const gateway = useSharedAccountGateway()
  const { reload } = useProfile()
  const navigate = useNavigate()
  const [params] = useSearchParams()
  const [input, setInput] = useState(params.get('token') ?? '')
  const [token, setToken] = useState<string>()
  const [preview, setPreview] = useState<InvitationPreview>()
  const [error, setError] = useState<string>()
  const [busy, setBusy] = useState<'inspect' | 'accept' | 'decline'>()

  async function inspect(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const found = tokenFrom(input)
    if (found === '') {
      setError('Cole o link ou o código do e-mail.')
      return
    }
    setBusy('inspect')
    setError(undefined)
    try {
      setPreview(await gateway.inspectInvitation(found))
      setToken(found)
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(undefined)
    }
  }

  async function answer(action: 'accept' | 'decline') {
    if (!token) return
    setBusy(action)
    setError(undefined)
    try {
      if (action === 'accept') {
        await gateway.acceptInvitation(token)
        await reload({ selectCouple: true })
        navigate('/', { replace: true })
      } else {
        await gateway.declineInvitation(token)
        navigate('/', { replace: true })
      }
    } catch (failure) {
      setError(toFailure(failure).message)
      setBusy(undefined)
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title="Aceitar convite do casal" />
      {error && (
        <Alert tone="error" role="alert">
          {error}
        </Alert>
      )}
      {preview ? (
        <Card
          heading={`${preview.invitedByName} convidou você para o perfil do casal`}
        >
          <div className="flex max-w-xl flex-col gap-4">
            <p className="text-sm text-muted-foreground">Válido até {formatDate(new Date(preview.expiresAt))}</p>
            <ul className="flex flex-col gap-3">
              {changes.map(({ icon: Icon, text }) => (
                <li key={text} className="flex items-start gap-3 text-sm">
                  <Icon className="mt-0.5 size-4 shrink-0 text-primary" aria-hidden="true" />
                  {text}
                </li>
              ))}
            </ul>
            <div className="flex flex-wrap gap-3">
              <Button loading={busy === 'accept'} disabled={busy !== undefined} onClick={() => void answer('accept')}>
                Aceitar convite
              </Button>
              <Button
                variant="secondary"
                loading={busy === 'decline'}
                disabled={busy !== undefined}
                onClick={() => void answer('decline')}
              >
                Agora não
              </Button>
            </div>
          </div>
        </Card>
      ) : (
        <Card heading="Cole o link do convite">
          <form className="flex max-w-lg flex-col gap-4" onSubmit={inspect} noValidate>
            <TextInput
              label="Link ou código do convite"
              value={input}
              autoComplete="off"
              onChange={(event) => setInput(event.target.value)}
            />
            <div>
              <Button type="submit" loading={busy === 'inspect'}>
                Ver convite
              </Button>
            </div>
          </form>
        </Card>
      )}
    </div>
  )
}
