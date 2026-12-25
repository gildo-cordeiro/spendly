import type { SharedAccountInvitation } from '@spendly/api-client'
import { LogOut, Mail, Plus } from 'lucide-react'
import { type FormEvent, useState } from 'react'
import { Alert, Button, Card, DetailsModal, TextInput } from '../../components/ui'
import { formatDate } from '../../lib/dates'
import { initials } from '../../lib/initials'
import { useProfile } from '../../profile/profileContext'
import { ErrorMessage } from '../ErrorMessage'
import { PageHeader } from '../PageHeader'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { SettlementSettingsCard } from '../settlement/SettlementSettingsCard'
import { useSharedAccountGateway } from './sharedAccountGateway'

const emailFormat = /^[^@\s]+@[^@\s]+\.[^@\s]+$/
const maxMembers = 2

export function SharedAccountPage() {
  useDocumentTitle('Conta compartilhada')
  const gateway = useSharedAccountGateway()
  const { account, reload } = useProfile()
  const invitations = useApiResource(`invitations:${account?.id ?? 'none'}`, async () =>
    account ? gateway.invitations() : [],
  )
  const [email, setEmail] = useState('')
  const [emailError, setEmailError] = useState<string>()
  const [message, setMessage] = useState<{ tone: 'success' | 'error'; text: string }>()
  const [busy, setBusy] = useState<string>()
  const [inviting, setInviting] = useState(false)
  const [confirmingLeave, setConfirmingLeave] = useState(false)

  const pending = (invitations.data ?? []).filter((invitation) => invitation.status === 'PENDING')
  const members = account?.members ?? []
  const hasVacancy = !invitations.loading && !invitations.failure && members.length + pending.length < maxMembers

  async function run(key: string, task: () => Promise<void>, success?: string): Promise<boolean> {
    setBusy(key)
    setMessage(undefined)
    try {
      await task()
      if (success) setMessage({ tone: 'success', text: success })
      return true
    } catch (error) {
      setMessage({ tone: 'error', text: toFailure(error).message })
      return false
    } finally {
      setBusy(undefined)
    }
  }

  async function invite(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const address = email.trim()
    if (!emailFormat.test(address)) {
      setEmailError('Informe um e-mail válido.')
      return
    }
    setEmailError(undefined)
    const sent = await run(
      'invite',
      async () => {
        await gateway.invite(address)
        setEmail('')
        await reload()
        invitations.reload()
      },
      'Convite enviado.',
    )
    if (sent) setInviting(false)
  }

  function resend(invitation: SharedAccountInvitation) {
    void run(`resend:${invitation.id}`, async () => {
      await gateway.invite(invitation.email)
      invitations.reload()
    }, 'Convite reenviado.')
  }

  function cancel(invitation: SharedAccountInvitation) {
    void run(
      `cancel:${invitation.id}`,
      async () => {
        await gateway.cancelInvitation(invitation.id)
        invitations.reload()
      },
      'Convite cancelado.',
    )
  }

  function leave() {
    void run('leave', async () => {
      await gateway.leave()
      setConfirmingLeave(false)
      await reload({ selectCouple: false })
    })
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Conta compartilhada"
        description="O perfil Casal tem no máximo 2 pessoas, com as mesmas permissões."
        actions={
          hasVacancy ? (
            <Button icon={<Plus aria-hidden="true" />} onClick={() => setInviting(true)}>
              {account ? 'Convidar alguém' : 'Convidar por e-mail'}
            </Button>
          ) : undefined
        }
      />
      {message && (
        <Alert tone={message.tone} role={message.tone === 'error' ? 'alert' : 'status'}>
          {message.text}
        </Alert>
      )}

      {account && (
        <Card heading={`Pessoas · ${members.length} de ${maxMembers}`}>
          <ul className="flex flex-col gap-3">
            {members.map((member) => (
              <li key={member.userId} className="flex items-center gap-3">
                <span
                  className="grid size-9 place-items-center rounded-full bg-secondary text-xs font-semibold"
                  aria-hidden="true"
                >
                  {initials(member.name)}
                </span>
                <span className="flex flex-col leading-tight">
                  <span className="text-sm font-semibold">{member.name}</span>
                  <span className="text-xs text-muted-foreground">
                    No casal desde {formatDate(new Date(member.joinedAt))}
                  </span>
                </span>
              </li>
            ))}
            {pending.map((invitation) => (
              <li key={invitation.id} className="flex flex-wrap items-center gap-3">
                <span className="grid size-9 place-items-center rounded-full border border-dashed border-border" aria-hidden="true">
                  <Mail className="size-4 text-muted-foreground" />
                </span>
                <span className="flex min-w-0 flex-1 flex-col leading-tight">
                  <span className="truncate text-sm font-semibold">{invitation.email}</span>
                  <span className="text-xs text-muted-foreground">Convite pendente</span>
                </span>
                <Button
                  variant="ghost"
                  size="sm"
                  loading={busy === `resend:${invitation.id}`}
                  disabled={busy !== undefined}
                  onClick={() => resend(invitation)}
                >
                  Reenviar convite
                </Button>
                <Button
                  variant="ghost"
                  size="sm"
                  loading={busy === `cancel:${invitation.id}`}
                  disabled={busy !== undefined}
                  onClick={() => cancel(invitation)}
                >
                  Cancelar convite
                </Button>
              </li>
            ))}
          </ul>
          {invitations.failure && <ErrorMessage failure={invitations.failure} onRetry={invitations.reload} />}
        </Card>
      )}

      {inviting && (
        <DetailsModal
          title={account ? 'Convidar alguém' : 'Convidar por e-mail'}
          subtitle="A pessoa recebe um link para aceitar"
          busy={busy === 'invite'}
          onClose={() => {
            setInviting(false)
            setEmailError(undefined)
          }}
        >
          <form className="flex flex-col gap-4" onSubmit={invite} aria-label="Convidar por e-mail" noValidate>
            {message?.tone === 'error' && <Alert tone="error" role="alert">{message.text}</Alert>}
            <p className="text-sm text-muted-foreground">
              Seus dados pessoais não são compartilhados: só o que for registrado no perfil Casal.
            </p>
            <TextInput
              label="E-mail de quem vai entrar"
              type="email"
              autoComplete="off"
              value={email}
              error={emailError}
              onChange={(event) => setEmail(event.target.value)}
            />
            <div className="form-actions">
              <Button variant="secondary" onClick={() => setInviting(false)} disabled={busy === 'invite'}>
                Cancelar
              </Button>
              <Button type="submit" loading={busy === 'invite'} disabled={busy !== undefined}>
                Enviar convite
              </Button>
            </div>
          </form>
        </DetailsModal>
      )}

      {account && members.length === 2 && <SettlementSettingsCard />}

      {account && (
        <Card heading="Sair do perfil do casal">
          <div className="flex max-w-lg flex-col gap-4">
            <p className="text-sm text-muted-foreground">
              Você continua com o perfil Pessoal, sem perder nada. Tudo que o casal registrou, inclusive por você, fica
              com quem permanece, que pode convidar outra pessoa.
            </p>
            {confirmingLeave ? (
              <div className="flex flex-wrap items-center gap-3" role="alertdialog" aria-label="Confirmar saída do casal">
                <span className="text-sm font-semibold">Sair do casal agora?</span>
                <Button variant="destructive" loading={busy === 'leave'} onClick={leave}>
                  Sair do casal
                </Button>
                <Button variant="secondary" disabled={busy === 'leave'} onClick={() => setConfirmingLeave(false)}>
                  Cancelar
                </Button>
              </div>
            ) : (
              <div>
                <Button variant="secondary" icon={<LogOut />} onClick={() => setConfirmingLeave(true)}>
                  Sair do casal
                </Button>
              </div>
            )}
          </div>
        </Card>
      )}
    </div>
  )
}
