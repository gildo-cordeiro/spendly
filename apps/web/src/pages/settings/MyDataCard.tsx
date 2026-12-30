import { Check } from 'lucide-react'
import { type FormEvent, type ReactNode, useState } from 'react'
import { useAuthSession, useSessionState } from '../../auth/authContext'
import { Alert, Button, Card, DetailsModal, TextInput } from '../../components/app'
import { toFailure } from '../expenses/useApiResource'

const MIN_PASSWORD_LENGTH = 8

function DataRow({ label, action, onAction, children }: { label: string; action?: string; onAction?: () => void; children: ReactNode }) {
  return (
    <div className="flex items-center justify-between gap-3 border-t border-border/60 py-3 first:border-t-0 first:pt-0 last:pb-0">
      <div className="min-w-0">
        <p className="text-xs text-muted-foreground">{label}</p>
        <div className="flex flex-wrap items-center gap-2 font-semibold break-all">{children}</div>
      </div>
      {action && (
        <Button variant="secondary" onClick={onAction}>
          {action}
        </Button>
      )}
    </div>
  )
}

function NameModal({ name, onClose, onSaved }: { name: string; onClose: () => void; onSaved: () => void }) {
  const session = useAuthSession()
  const [value, setValue] = useState(name)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  async function submit(event: FormEvent) {
    event.preventDefault()
    setError(undefined)
    setBusy(true)
    try {
      await session.updateName(value.trim())
      onSaved()
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <DetailsModal title="Editar nome" subtitle="Aparece para quem divide o casal com você" busy={busy} onClose={onClose}>
      <form className="flex flex-col gap-4" onSubmit={submit} noValidate>
        {error && <Alert tone="error" role="alert">{error}</Alert>}
        <TextInput label="Nome" value={value} maxLength={100} autoComplete="name" onChange={(event) => setValue(event.target.value)} />
        <div className="form-actions">
          <Button variant="secondary" type="button" onClick={onClose} disabled={busy}>
            Cancelar
          </Button>
          <Button type="submit" loading={busy} disabled={value.trim() === ''}>
            Salvar
          </Button>
        </div>
      </form>
    </DetailsModal>
  )
}

function PasswordModal({ onClose, onSaved }: { onClose: () => void; onSaved: () => void }) {
  const session = useAuthSession()
  const [current, setCurrent] = useState('')
  const [next, setNext] = useState('')
  const [confirmation, setConfirmation] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  const tooShort = next !== '' && [...next].length < MIN_PASSWORD_LENGTH
  const mismatch = confirmation !== '' && confirmation !== next

  async function submit(event: FormEvent) {
    event.preventDefault()
    setError(undefined)
    setBusy(true)
    try {
      await session.changePassword(current, next)
      onSaved()
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <DetailsModal title="Trocar senha" subtitle="Os outros aparelhos saem da conta depois da troca" busy={busy} onClose={onClose}>
      <form className="flex flex-col gap-4" onSubmit={submit} noValidate>
        {error && <Alert tone="error" role="alert">{error}</Alert>}
        <TextInput label="Senha atual" type="password" autoComplete="current-password" value={current} onChange={(event) => setCurrent(event.target.value)} />
        <TextInput
          label="Nova senha"
          type="password"
          autoComplete="new-password"
          value={next}
          hint="Mínimo de 8 caracteres"
          error={tooShort ? 'Use pelo menos 8 caracteres.' : undefined}
          onChange={(event) => setNext(event.target.value)}
        />
        <TextInput
          label="Confirmar nova senha"
          type="password"
          autoComplete="new-password"
          value={confirmation}
          error={mismatch ? 'As senhas não são iguais.' : undefined}
          onChange={(event) => setConfirmation(event.target.value)}
        />
        <div className="form-actions">
          <Button variant="secondary" type="button" onClick={onClose} disabled={busy}>
            Cancelar
          </Button>
          <Button type="submit" loading={busy} disabled={current === '' || next === '' || tooShort || confirmation !== next}>
            Salvar senha
          </Button>
        </div>
      </form>
    </DetailsModal>
  )
}

export function MyDataCard() {
  const state = useSessionState()
  const [modal, setModal] = useState<'name' | 'password'>()
  const [notice, setNotice] = useState<string>()
  if (state.status !== 'signedIn') return null
  const { user } = state

  function saved(message: string) {
    setModal(undefined)
    setNotice(message)
  }

  return (
    <Card heading="Meus dados">
      {notice && (
        <Alert tone="success" role="status" className="mb-4">
          {notice}
        </Alert>
      )}
      {modal === 'name' && <NameModal name={user.name} onClose={() => setModal(undefined)} onSaved={() => saved('Nome salvo.')} />}
      {modal === 'password' && <PasswordModal onClose={() => setModal(undefined)} onSaved={() => saved('Senha trocada.')} />}
      <DataRow label="Nome" action="Editar" onAction={() => { setNotice(undefined); setModal('name') }}>
        {user.name}
      </DataRow>
      <DataRow label="E-mail">
        {user.email}
        {user.emailVerified && (
          <span className="inline-flex items-center gap-1 rounded-full bg-success-soft px-2 py-0.5 text-xs font-semibold text-success-text">
            <Check className="size-3" aria-hidden="true" />
            verificado
          </span>
        )}
      </DataRow>
      <DataRow label="Senha" action="Trocar" onAction={() => { setNotice(undefined); setModal('password') }}>
        <span aria-label="Senha oculta">••••••••••</span>
      </DataRow>
    </Card>
  )
}
