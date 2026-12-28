import type { PendingIncome, Spendable } from '@spendly/api-client'
import { useCallback, useEffect, useState } from 'react'
import { CountUp } from '../../components/charts/CountUp'
import { Alert, Button, DetailsModal, MoneyInput } from '../../components/ui'
import { cn } from '../../lib/cn'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { toFailure } from '../expenses/useApiResource'
import { useExpensesGateway } from '../expenses/expensesGateway'

const shortDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })

const linkButton =
  'rounded-lg font-semibold text-primary outline-none focus-visible:ring-2 focus-visible:ring-ring'

export function SpendableHeadline({ spendable, onChanged }: { spendable: Spendable; onChanged: () => void }) {
  const [open, setOpen] = useState(false)
  const negative = spendable.spendableCents < 0
  return (
    <div className="flex flex-col">
      <CountUp
        cents={spendable.spendableCents}
        className={cn('text-3xl font-bold tabular-nums', negative ? 'text-destructive-text' : 'text-success-text')}
      />
      <span className="text-sm text-muted-foreground">
        até {shortDate.format(spendable.until)} · conta {formatBrl(spendable.accountBalanceCents)} −{' '}
        {formatBrl(spendable.payableCents)} a pagar
        {spendable.savingsMissingCents > 0 && ` e ${formatBrl(spendable.savingsMissingCents)} a guardar`} ·{' '}
        <button type="button" aria-haspopup="dialog" className={linkButton} onClick={() => setOpen(true)}>
          ver detalhes
        </button>
      </span>
      {open && <SpendableDetails spendable={spendable} onChanged={onChanged} onClose={() => setOpen(false)} />}
    </div>
  )
}

function SpendableDetails({ spendable, onChanged, onClose }: { spendable: Spendable; onChanged: () => void; onClose: () => void }) {
  const gateway = useExpensesGateway()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  async function received(income: PendingIncome) {
    setBusy(true)
    setError(undefined)
    try {
      await gateway.markIncomeReceived(income.id)
      onChanged()
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <DetailsModal title="Quanto posso gastar" subtitle={`até ${shortDate.format(spendable.until)}`} busy={busy} onClose={onClose}>
      <div className="flex flex-col gap-4">
        {error && <Alert tone="error" role="alert">{error}</Alert>}
        <p className="text-3xl font-bold text-success-text tabular-nums">{formatBrl(spendable.spendableCents)}</p>
        <dl className="flex flex-col gap-1 text-sm">
          <div className="flex justify-between gap-3">
            <dt>Saldo na conta</dt>
            <dd className="font-semibold tabular-nums">{formatBrl(spendable.accountBalanceCents)}</dd>
          </div>
        </dl>
        <p className="-mt-3 text-xs text-muted-foreground">calculado: receitas − pagos − guardado em metas</p>
        {spendable.pendingReceipts.length > 0 && (
          <section aria-label="Receitas que podem já ter caído" className="flex flex-col gap-2">
            <h3 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">Já caiu?</h3>
            <ul className="flex flex-col gap-2">
              {spendable.pendingReceipts.map((income) => (
                <li key={income.id} className="flex items-center justify-between gap-3 text-sm">
                  <span className="flex flex-col">
                    <span>{income.description}</span>
                    <span className="text-xs text-muted-foreground">
                      <time dateTime={toIsoDate(income.date)}>{shortDate.format(income.date)}</time> · {formatBrl(income.amountCents)}
                    </span>
                  </span>
                  <Button size="sm" variant="secondary" aria-label={`Marcar ${income.description} como recebida`} disabled={busy} onClick={() => received(income)}>
                    Já caiu
                  </Button>
                </li>
              ))}
            </ul>
          </section>
        )}
        <section aria-label="O que vence até o próximo salário" className="flex flex-col gap-2">
          <h3 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">Ainda vence até {shortDate.format(spendable.until)}</h3>
          {spendable.payables.length === 0 ? (
            <p className="text-sm text-muted-foreground">Nada pendente nesse período.</p>
          ) : (
            <ul className="flex flex-col gap-2">
              {spendable.payables.map((payable) => (
                <li key={`${payable.expenseId}-${toIsoDate(payable.dueDate)}`} className="flex justify-between gap-3 text-sm">
                  <span className="flex flex-col">
                    <span>{payable.description}</span>
                    <time className="text-xs text-muted-foreground" dateTime={toIsoDate(payable.dueDate)}>
                      {shortDate.format(payable.dueDate)}
                    </time>
                  </span>
                  <span className="font-semibold text-destructive-text tabular-nums">− {formatBrl(payable.amountCents)}</span>
                </li>
              ))}
            </ul>
          )}
          {spendable.savingsMissingCents > 0 && (
            <div className="flex justify-between gap-3 text-sm">
              <span className="flex flex-col">
                <span>Falta guardar no mês</span>
                <span className="text-xs text-muted-foreground">pelo plano de poupança</span>
              </span>
              <span className="font-semibold text-destructive-text tabular-nums">− {formatBrl(spendable.savingsMissingCents)}</span>
            </div>
          )}
        </section>
        <div className="form-actions">
          <Button onClick={onClose}>Fechar</Button>
        </div>
      </div>
    </DetailsModal>
  )
}

export function SpendableSetup({ onChanged }: { onChanged: () => void }) {
  const gateway = useExpensesGateway()
  const [open, setOpen] = useState(false)
  const loadIncomes = useCallback(() => gateway.accountBalance().then((state) => state.futureIncomes), [gateway])
  return (
    <div className="flex flex-col gap-2">
      <span className="text-sm text-muted-foreground">
        Informe o saldo da conta uma vez para ver quanto você pode gastar até o próximo salário.
      </span>
      <Button className="self-start" variant="secondary" aria-haspopup="dialog" onClick={() => setOpen(true)}>
        Informar o saldo da conta
      </Button>
      {open && (
        <SetupModal
          loadIncomes={loadIncomes}
          save={async (balanceCents, receivedIncomeIds) => {
            await gateway.startAccountBalance({ balanceCents, receivedIncomeIds })
            onChanged()
          }}
          onClose={() => setOpen(false)}
        />
      )}
    </div>
  )
}

type SetupModalProps = {
  loadIncomes: () => Promise<PendingIncome[]>
  save: (balanceCents: number, receivedIncomeIds: Set<string>) => Promise<void>
  onClose: () => void
}

function SetupModal({ loadIncomes, save, onClose }: SetupModalProps) {
  const [incomes, setIncomes] = useState<PendingIncome[]>()
  const [balance, setBalance] = useState<number | null>(null)
  const [received, setReceived] = useState<Set<string>>(new Set())
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  useEffect(() => {
    let active = true
    loadIncomes().then(
      (loaded) => active && setIncomes(loaded),
      (failure: unknown) => active && setError(toFailure(failure).message),
    )
    return () => {
      active = false
    }
  }, [loadIncomes])

  async function submit() {
    if (balance === null) return
    setBusy(true)
    setError(undefined)
    try {
      await save(balance, received)
      onClose()
    } catch (failure) {
      setError(toFailure(failure).message)
      setBusy(false)
    }
  }

  return (
    <DetailsModal title="Com quanto você começa?" busy={busy} onClose={onClose}>
      <div className="flex flex-col gap-4">
        {error && <Alert tone="error" role="alert">{error}</Alert>}
        <p className="text-sm text-muted-foreground">
          Informe o saldo da conta hoje, uma única vez. Depois o Spendly calcula sozinho pelas receitas, pagamentos e metas.
        </p>
        <MoneyInput label="Saldo da conta hoje" valueCents={balance} onChange={setBalance} disabled={busy} />
        {incomes && incomes.length > 0 && (
          <fieldset className="flex flex-col gap-2">
            <legend className="text-xs font-bold tracking-wide text-muted-foreground uppercase">
              Receitas com data futura: já caíram?
            </legend>
            {incomes.map((income) => (
              <label key={income.id} className="flex items-center gap-3 text-sm">
                <input
                  type="checkbox"
                  checked={received.has(income.id)}
                  disabled={busy}
                  onChange={(event) =>
                    setReceived((current) => {
                      const next = new Set(current)
                      if (event.target.checked) next.add(income.id)
                      else next.delete(income.id)
                      return next
                    })
                  }
                />
                <span>
                  {income.description} · {shortDate.format(income.date)} · {formatBrl(income.amountCents)}
                </span>
              </label>
            ))}
          </fieldset>
        )}
        <div className="form-actions">
          <Button variant="secondary" disabled={busy} onClick={onClose}>
            Cancelar
          </Button>
          <Button disabled={busy || balance === null || incomes === undefined} onClick={submit}>
            Salvar
          </Button>
        </div>
      </div>
    </DetailsModal>
  )
}
