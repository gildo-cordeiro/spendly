import type { Card, CardInvoiceSummary, CardRequest } from '@spendly/api-client'
import { Archive, ArchiveArrowUp, CreditCard, Pencil, Plus } from 'lucide-react'
import { useState } from 'react'
import { Alert, Button, Card as Panel, DetailsModal } from '../../components/app'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { CardForm } from './CardForm'
import { cardBrandLabels, cardLabel } from './cardLabels'

type Editing = { mode: 'create' } | { mode: 'edit'; card: Card }

const dueFormat = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })
const invoiceKey = (invoice: CardInvoiceSummary) => `${invoice.cardId}:${invoice.month}`

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })

export function CardsPage() {
  useDocumentTitle('Cartões')
  const gateway = useExpensesGateway()
  const [editing, setEditing] = useState<Editing>()
  const [notice, setNotice] = useState<string>()
  const [actionError, setActionError] = useState<string>()
  const [busyCard, setBusyCard] = useState<string>()
  const [confirming, setConfirming] = useState<string>()
  const cards = useApiResource('cards:all', () => gateway.listCards(true))
  const invoices = useApiResource('cards:invoices', () => gateway.listCardInvoices())

  const sorted = [...(cards.data ?? [])].sort((a, b) => collator.compare(a.name, b.name))
  const active = sorted.filter((card) => !card.archived)
  const archived = sorted.filter((card) => card.archived)
  const today = toIsoDate(new Date())
  const invoicesByCard = new Map<string, CardInvoiceSummary[]>()
  for (const invoice of invoices.data ?? []) {
    invoicesByCard.set(invoice.cardId, [...(invoicesByCard.get(invoice.cardId) ?? []), invoice])
  }

  async function save(request: CardRequest) {
    if (editing?.mode === 'edit') {
      await gateway.updateCard(editing.card.id, request)
      setNotice(`Cartão ${request.name} atualizado.`)
    } else {
      await gateway.createCard(request)
      setNotice(`Cartão ${request.name} criado.`)
    }
    setEditing(undefined)
    setActionError(undefined)
    cards.reload()
  }

  async function setArchived(card: Card, archive: boolean) {
    setBusyCard(card.id)
    setNotice(undefined)
    setActionError(undefined)
    try {
      if (archive) await gateway.archiveCard(card.id)
      else await gateway.unarchiveCard(card.id)
      if (editing?.mode === 'edit' && editing.card.id === card.id) setEditing(undefined)
      setNotice(archive ? `Cartão ${card.name} arquivado. As compras dele continuam no histórico.` : `Cartão ${card.name} reativado.`)
      cards.reload()
    } catch (error) {
      setActionError(toFailure(error).message)
    } finally {
      setBusyCard(undefined)
    }
  }

  async function changeInvoice(card: Card, invoice: CardInvoiceSummary, paid: boolean) {
    setBusyCard(card.id)
    setNotice(undefined)
    setActionError(undefined)
    try {
      if (paid) await gateway.payCardInvoice(card.id, invoice.month)
      else await gateway.unpayCardInvoice(card.id, invoice.month)
      setConfirming(undefined)
      const label = formatReferenceMonth(invoice.month)
      setNotice(
        paid
          ? `Fatura de ${label} do cartão ${card.name} marcada como paga.`
          : `Pagamento da fatura de ${label} do cartão ${card.name} desfeito.`,
      )
      invoices.reload()
    } catch (error) {
      setActionError(toFailure(error).message)
    } finally {
      setBusyCard(undefined)
    }
  }

  function renderInvoice(card: Card, invoice: CardInvoiceSummary, overdue: boolean) {
    const label = formatReferenceMonth(invoice.month)
    const busy = busyCard === card.id
    if (invoice.paid) {
      return (
        <div key={invoice.month} className="ml-[52px] flex items-center gap-2 text-sm text-success-text">
          <span>
            ✓ Fatura de {label} paga · {formatBrl(invoice.amountCents)}
          </span>
          <Button variant="ghost" className="ml-auto" disabled={busy} onClick={() => changeInvoice(card, invoice, false)}>
            Desfazer
          </Button>
        </div>
      )
    }
    const asking = confirming === invoiceKey(invoice)
    return (
      <div
        key={invoice.month}
        className={`ml-[52px] flex flex-wrap items-center gap-3 rounded-xl px-3 py-2 text-sm ${overdue ? 'bg-destructive-soft text-destructive-text' : 'bg-secondary/60'}`}
      >
        <span className="min-w-0 flex-1">
          Fatura de <strong>{label}</strong> · {overdue ? 'venceu' : 'vence'}{' '}
          <time dateTime={toIsoDate(invoice.dueDate)}>{dueFormat.format(invoice.dueDate)}</time>
          <br />
          <strong>{formatBrl(invoice.amountCents)}</strong> em aberto
        </span>
        {asking ? (
          <>
            <span>Marcar como paga?</span>
            <Button disabled={busy} onClick={() => changeInvoice(card, invoice, true)}>
              Confirmar
            </Button>
            <Button variant="ghost" onClick={() => setConfirming(undefined)}>
              Cancelar
            </Button>
          </>
        ) : (
          <Button aria-label={`Pagar fatura de ${label} do ${card.name}`} onClick={() => setConfirming(invoiceKey(invoice))}>
            Pagar fatura
          </Button>
        )}
      </div>
    )
  }

  function renderRows(items: Card[]) {
    return (
      <ul className="-mx-2 flex flex-col">
        {items.map((card) => (
          <li key={card.id} className="flex flex-col gap-2 rounded-xl px-2 py-2.5 hover:bg-secondary/50">
            <div className="flex items-center gap-3">
            <span
              className="inline-flex size-10 items-center justify-center rounded-xl text-white"
              style={{ backgroundColor: card.color }}
              aria-hidden="true"
            >
              <CreditCard className="size-5" />
            </span>
            <span className="flex min-w-0 flex-1 flex-col">
              <span className="truncate font-medium">
                {cardLabel(card)}
              </span>
              <span className="text-xs text-muted-foreground">
                {cardBrandLabels[card.brand]} · fecha dia {card.closingDay} · vence dia {card.dueDay}
              </span>
            </span>
            {!card.archived && (
              <Button
                variant="ghost"
                aria-label={`Editar ${card.name}`}
                icon={<Pencil aria-hidden="true" />}
                onClick={() => setEditing({ mode: 'edit', card })}
              />
            )}
            <Button
              variant="ghost"
              aria-label={`${card.archived ? 'Reativar' : 'Arquivar'} ${card.name}`}
              icon={card.archived ? <ArchiveArrowUp aria-hidden="true" /> : <Archive aria-hidden="true" />}
              disabled={busyCard === card.id}
              onClick={() => setArchived(card, !card.archived)}
            />
            </div>
            {!card.archived &&
              (invoicesByCard.get(card.id) ?? []).map((invoice) =>
                renderInvoice(card, invoice, !invoice.paid && toIsoDate(invoice.dueDate) < today),
              )}
          </li>
        ))}
      </ul>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Cartões"
        description="Cadastre seus cartões de crédito para as parcelas caírem no vencimento da fatura."
        actions={
          <Button icon={<Plus aria-hidden="true" />} onClick={() => setEditing({ mode: 'create' })}>
            Novo cartão
          </Button>
        }
      />

      <div role="status" className="empty:sr-only">
        {notice && <Alert tone="success">{notice}</Alert>}
      </div>
      <div role="alert" className="empty:sr-only">
        {actionError && <Alert tone="error">{actionError}</Alert>}
      </div>

      {editing && (
        <DetailsModal
          title={editing.mode === 'edit' ? 'Editar cartão' : 'Novo cartão'}
          subtitle={editing.mode === 'edit' ? editing.card.name : 'Fechamento e vencimento da fatura'}
          onClose={() => setEditing(undefined)}
        >
          <CardForm
            key={editing.mode === 'edit' ? editing.card.id : 'new'}
            card={editing.mode === 'edit' ? editing.card : undefined}
            onSubmit={save}
            onCancel={() => setEditing(undefined)}
          />
        </DetailsModal>
      )}

      {cards.failure ? (
        <Panel>
          <ErrorMessage failure={cards.failure} onRetry={cards.reload} />
        </Panel>
      ) : cards.data === undefined ? (
        <p className="text-sm text-muted-foreground" role="status">
          Carregando cartões…
        </p>
      ) : (
        <>
          <Panel heading="Cartões ativos">
            {active.length === 0 ? (
              <p className="text-sm text-muted-foreground">Nenhum cartão cadastrado.</p>
            ) : (
              renderRows(active)
            )}
          </Panel>
          {archived.length > 0 && <Panel heading="Arquivados">{renderRows(archived)}</Panel>}
        </>
      )}
    </div>
  )
}
