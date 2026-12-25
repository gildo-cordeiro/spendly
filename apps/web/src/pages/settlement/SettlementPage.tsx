import type { Settlement, SettlementPayment, SettlementPerson } from '@spendly/api-client'
import { ArrowRight, HandCoins, Settings2, Trash2 } from 'lucide-react'
import { type ReactNode, useState } from 'react'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Alert, Button, Card, DetailsModal, Table } from '../../components/ui'
import { cn } from '../../lib/cn'
import { formatDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useActiveProfile } from '../../profile/profileContext'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { SettlementPaymentForm } from './SettlementPaymentForm'
import { SettlementSettingsForm } from './SettlementSettingsForm'
import { useSettlementEnabled } from './settlementEnabled'
import { useSettlementGateway } from './settlementGateway'

type Dialog = 'payment' | 'settings' | 'removal'

function personColor(settlement: Settlement, person: SettlementPerson) {
  return person.id === settlement.people[0]?.id ? 'var(--mascot-blue)' : 'var(--mascot-coral)'
}

function Avatar({ person, color }: { person: SettlementPerson; color: string }) {
  return (
    <span
      aria-hidden="true"
      style={{ background: color }}
      className="grid size-10 shrink-0 place-items-center rounded-full text-sm font-bold text-white"
    >
      {person.name.charAt(0).toUpperCase()}
    </span>
  )
}

function RuleLabel({ settlement }: { settlement: Settlement }) {
  const { rule } = settlement
  const since = rule.effectiveFrom ? ` · em vigor desde ${formatReferenceMonth(rule.effectiveFrom).toLowerCase()}` : ''
  if (rule.mode === 'INCOME') return <>Proporcional à renda do mês{since}</>
  if (rule.mode === 'CUSTOM' && rule.customBasisPoints != null) {
    const [first, second] = settlement.people
    const firstShare = rule.customUserId === first?.id ? rule.customBasisPoints : 10_000 - rule.customBasisPoints
    return (
      <>
        Personalizado ({first?.name.split(' ')[0]} {firstShare / 100}% · {second?.name.split(' ')[0]} {(10_000 - firstShare) / 100}%){since}
      </>
    )
  }
  return <>Meio a meio (50/50){since}</>
}

function Hero({ settlement }: { settlement: Settlement }) {
  const { debtor, creditor } = settlement
  const settled = settlement.owedCents === 0 || !debtor || !creditor
  return (
    <section
      aria-label="Saldo do mês"
      className="relative overflow-hidden rounded-3xl bg-linear-to-br from-primary-strong via-primary to-accent p-7 text-primary-foreground shadow-float"
    >
      <div className="flex flex-wrap items-center justify-between gap-6">
        <div>
          <p className="text-sm opacity-90">Saldo de {formatReferenceMonth(settlement.month).toLowerCase()}</p>
          <p className="mt-1 font-display text-3xl font-bold sm:text-4xl">
            {settled ? 'Tudo acertado' : `${debtor.name} deve ${formatBrl(settlement.owedCents)} a ${creditor.name}`}
          </p>
          <p className="mt-2 text-sm opacity-90">
            Regra deste mês: <RuleLabel settlement={settlement} />
          </p>
        </div>
        {!settled && (
          <div className="flex items-center gap-3 rounded-2xl bg-white/15 px-5 py-4" aria-hidden="true">
            <Avatar person={debtor} color={personColor(settlement, debtor)} />
            <div className="text-center">
              <ArrowRight className="mx-auto size-6" />
              <p className="text-sm font-bold">{formatBrl(settlement.owedCents)}</p>
            </div>
            <Avatar person={creditor} color={personColor(settlement, creditor)} />
          </div>
        )}
      </div>
    </section>
  )
}

function MemberCard({ settlement, index }: { settlement: Settlement; index: number }) {
  const member = settlement.members[index]
  const balance = member.balanceCents
  return (
    <Card className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <Avatar person={member.person} color={personColor(settlement, member.person)} />
        <div>
          <p className="font-semibold">{member.person.name}</p>
          <p className="text-xs text-muted-foreground">participação {member.shareBasisPoints / 100}%</p>
        </div>
        <span
          className={cn(
            'ml-auto rounded-full px-3 py-1 text-sm font-semibold',
            balance > 0 && 'bg-success-soft text-success-text',
            balance < 0 && 'bg-destructive-soft text-destructive-text',
            balance === 0 && 'bg-muted text-muted-foreground',
          )}
        >
          {balance > 0 ? `A receber ${formatBrl(balance)}` : balance < 0 ? `A pagar ${formatBrl(-balance)}` : 'Em dia'}
        </span>
      </div>
      <dl className="grid grid-cols-2 gap-3 text-sm">
        <div className="rounded-xl bg-muted/60 p-3">
          <dt className="text-xs text-muted-foreground">Pagou no mês</dt>
          <dd className="mt-1 text-lg font-bold">{formatBrl(member.paidCents)}</dd>
        </div>
        <div className="rounded-xl bg-muted/60 p-3">
          <dt className="text-xs text-muted-foreground">Parte esperada</dt>
          <dd className="mt-1 text-lg font-bold">{formatBrl(member.shareCents)}</dd>
        </div>
      </dl>
    </Card>
  )
}

export function SettlementPage() {
  useDocumentTitle('Acerto de contas')
  const gateway = useSettlementGateway()
  const { reload: reloadMenu } = useSettlementEnabled()
  const profile = useActiveProfile()
  const [month] = useReferenceMonth()
  const [dialog, setDialog] = useState<Dialog>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  const [notice, setNotice] = useState<string>()

  const [removing, setRemoving] = useState<SettlementPayment>()
  const resource = useApiResource<Settlement | undefined>(`settlement:${profile}:${month}`, () =>
    profile === 'COUPLE' ? gateway.get(month) : Promise.resolve(undefined),
  )
  const settlement = resource.data

  async function run(action: () => Promise<void>, message: string) {
    setBusy(true)
    setError(undefined)
    setNotice(undefined)
    try {
      await action()
      setDialog(undefined)
      setNotice(message)
      resource.reload()
      reloadMenu()
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(false)
    }
  }

  function open(next: Dialog) {
    setError(undefined)
    setDialog(next)
  }

  const ready = settlement?.enabled && settlement.members.length === 2
  const actions = settlement && profile === 'COUPLE' && (
    <div className="flex flex-wrap gap-3">
      <Button variant="secondary" icon={<Settings2 aria-hidden="true" />} onClick={() => open('settings')}>
        Configurar
      </Button>
      {ready && (
        <Button icon={<HandCoins aria-hidden="true" />} onClick={() => open('payment')}>
          Registrar acerto
        </Button>
      )}
    </div>
  )

  let content: ReactNode
  if (profile !== 'COUPLE') {
    content = (
      <Card>
        <p className="text-sm text-muted-foreground">O acerto de contas é do perfil Casal. Escolha Casal no menu para ver.</p>
      </Card>
    )
  } else if (resource.failure) {
    content = (
      <Card>
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      </Card>
    )
  } else if (!settlement) {
    content = (
      <p role="status" className="text-sm text-muted-foreground">
        Carregando o acerto…
      </p>
    )
  } else if (!settlement.enabled) {
    content = (
      <Card className="flex flex-col items-start gap-3">
        <p className="font-semibold">O acerto de contas está desligado.</p>
        <p className="text-sm text-muted-foreground">Nada foi apagado. Ao ligar de novo, os saldos e os acertos voltam.</p>
        <Button onClick={() => open('settings')}>Ligar o acerto</Button>
      </Card>
    )
  } else if (settlement.members.length < 2) {
    content = (
      <Card>
        <p className="text-sm text-muted-foreground">O acerto de contas precisa dos dois integrantes do casal. Convide a outra pessoa em Conta compartilhada.</p>
      </Card>
    )
  } else {
    content = (
      <>
        <Hero settlement={settlement} />
        <div className="grid gap-4 md:grid-cols-2">
          <MemberCard settlement={settlement} index={0} />
          <MemberCard settlement={settlement} index={1} />
        </div>
        <Table
          caption={`Despesas do casal em ${formatReferenceMonth(settlement.month).toLowerCase()}`}
          rows={settlement.expenses}
          rowKey={(row) => `${row.expenseId}:${row.date.toISOString()}`}
          emptyMessage="Nenhuma despesa do casal vence neste mês."
          columns={[
            { key: 'date', header: 'Data', render: (row) => formatDate(row.date) },
            { key: 'description', header: 'Descrição', render: (row) => <span className="font-medium">{row.description}</span> },
            { key: 'category', header: 'Categoria', render: (row) => row.categoryName },
            {
              key: 'paidBy',
              header: 'Quem pagou',
              render: (row) => (
                <span className="inline-flex items-center gap-2">
                  <span aria-hidden="true" className="size-2.5 rounded-full" style={{ background: personColor(settlement, row.paidBy) }} />
                  {row.paidBy.name}
                </span>
              ),
            },
            { key: 'amount', header: 'Valor', align: 'end', render: (row) => <span className="font-semibold">{formatBrl(row.amountCents)}</span> },
          ]}
        />
        <Table
          caption="Histórico de acertos"
          rows={settlement.payments}
          rowKey={(row) => row.id}
          emptyMessage="Nenhum acerto registrado ainda."
          columns={[
            { key: 'date', header: 'Data', render: (row) => formatDate(row.settledOn) },
            { key: 'payer', header: 'Quem pagou', render: (row) => row.payer.name },
            { key: 'receiver', header: 'Quem recebeu', render: (row) => row.receiver.name },
            { key: 'month', header: 'Mês quitado', render: (row) => formatReferenceMonth(row.month) },
            { key: 'note', header: 'Observação', render: (row) => row.note ?? '' },
            { key: 'amount', header: 'Valor', align: 'end', render: (row) => <span className="font-semibold">{formatBrl(row.amountCents)}</span> },
            {
              key: 'remove',
              header: 'Ações',
              align: 'end',
              render: (row: SettlementPayment) => (
                <Button
                  variant="ghost"
                  size="sm"
                  aria-label={`Remover o acerto de ${formatBrl(row.amountCents)} em ${formatDate(row.settledOn)}`}
                  disabled={busy}
                  onClick={() => {
                    setRemoving(row)
                    open('removal')
                  }}
                >
                  <Trash2 aria-hidden="true" />
                </Button>
              ),
            },
          ]}
        />
      </>
    )
  }

  return (
    <div className="flex flex-col gap-6" aria-busy={resource.loading || undefined}>
      <PageHeader
        eyebrow="Casal"
        title="Acerto de contas"
        description="Quanto cada um pagou das despesas do casal e quem deve a quem."
        actions={actions}
      />
      {error && !dialog && (
        <Alert tone="error" role="alert">
          {error}
        </Alert>
      )}
      {notice && (
        <Alert tone="success" role="status">
          {notice}
        </Alert>
      )}
      {content}
      {dialog === 'payment' && settlement && (
        <DetailsModal title="Registrar acerto" subtitle={formatReferenceMonth(month)} busy={busy} onClose={() => setDialog(undefined)}>
          <SettlementPaymentForm
            settlement={settlement}
            month={month}
            busy={busy}
            error={error}
            onCancel={() => setDialog(undefined)}
            onSave={(request) => run(() => gateway.addPayment(request), 'Acerto registrado.')}
          />
        </DetailsModal>
      )}
      {dialog === 'removal' && removing && (
        <DetailsModal title="Remover acerto?" subtitle={formatBrl(removing.amountCents)} busy={busy} onClose={() => setDialog(undefined)}>
          <div className="flex flex-col gap-4">
            <p className="text-sm">
              O acerto de {formatBrl(removing.amountCents)} entre {removing.payer.name} e {removing.receiver.name} deixa de abater o saldo.
            </p>
            <div className="form-actions">
              <Button variant="secondary" onClick={() => setDialog(undefined)} disabled={busy}>
                Cancelar
              </Button>
              <Button loading={busy} onClick={() => void run(() => gateway.removePayment(removing.id), 'Acerto removido.')}>
                Remover
              </Button>
            </div>
          </div>
        </DetailsModal>
      )}
      {dialog === 'settings' && settlement && (
        <DetailsModal title="Configurar acerto de contas" subtitle="Vale para o casal" busy={busy} onClose={() => setDialog(undefined)}>
          <SettlementSettingsForm
            settlement={settlement}
            busy={busy}
            error={error}
            onCancel={() => setDialog(undefined)}
            onSave={(request) => run(() => gateway.updateSettings(request), 'Configuração salva.')}
          />
        </DetailsModal>
      )}
    </div>
  )
}
