import type { Card, CardInvoiceDetail, CardInvoicePurchase, CardRequest } from '@spendly/api-client'
import { Archive, ChevronLeft, ChevronRight, Pencil } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Link, useNavigate, useParams, useSearchParams } from 'react-router'
import { Alert, Button, Card as Panel, DetailsModal, Table, type TableColumn } from '../../components/app'
import { buttonVariants } from '../../components/app/buttonVariants'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { addMonths, currentReferenceMonth, formatReferenceMonth, isReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { CardForm } from './CardForm'
import { cardBrandLabels, cardLabel } from './cardLabels'

const dateFormat = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit', year: 'numeric' })
const shortDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })

const registeredFormat = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit', timeZone: 'America/Fortaleza' })

const statusLabels: Record<CardInvoiceDetail['status'], string> = {
  OPEN: 'Aberta',
  CLOSED: 'Fechada',
  PAID: 'Paga',
}

const statusStyles: Record<CardInvoiceDetail['status'], string> = {
  OPEN: 'bg-warning-soft text-warning-text',
  CLOSED: 'bg-secondary text-secondary-foreground',
  PAID: 'bg-success-soft text-success-text',
}

type SortKey = 'registered' | 'purchase' | 'description' | 'amount'
type Sort = { key: SortKey; direction: 'ascending' | 'descending' }

const sortLabels: Record<SortKey, string> = {
  registered: 'data de lançamento',
  purchase: 'data da compra',
  description: 'nome',
  amount: 'valor',
}

const defaultSort: Sort = { key: 'registered', direction: 'descending' }
const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })

const sortValues: Record<SortKey, (a: CardInvoicePurchase, b: CardInvoicePurchase) => number> = {
  registered: (a, b) => a.registeredAt.getTime() - b.registeredAt.getTime(),
  purchase: (a, b) => a.date.getTime() - b.date.getTime(),
  description: (a, b) => collator.compare(a.description, b.description),
  amount: (a, b) => a.amountCents - b.amountCents,
}

/** Ordena só a exibição; a ordem da API (lançamento, mais recentes primeiro) desempata. */
function sortPurchases(purchases: CardInvoicePurchase[], sort: Sort) {
  const factor = sort.direction === 'ascending' ? 1 : -1
  return [...purchases].sort((a, b) => factor * sortValues[sort.key](a, b))
}

export function CardInvoicePage() {
  useDocumentTitle('Fatura do cartão')
  const gateway = useExpensesGateway()
  const navigate = useNavigate()
  const { cardId = '' } = useParams()
  const [search] = useSearchParams()
  const requested = search.get('mes')
  const [sort, setSort] = useState<Sort>(defaultSort)
  const [editing, setEditing] = useState(false)
  const [asking, setAsking] = useState(false)
  const [busy, setBusy] = useState(false)
  const [notice, setNotice] = useState<string>()
  const [actionError, setActionError] = useState<string>()

  const cards = useApiResource('cards:all', () => gateway.listCards(true))
  const summaries = useApiResource('cards:invoices', () => gateway.listCardInvoices())
  const month =
    requested && isReferenceMonth(requested)
      ? requested
      : (summaries.data?.find((invoice) => invoice.cardId === cardId && !invoice.paid)?.month ??
        (summaries.loading ? undefined : currentReferenceMonth()))
  useEffect(() => {
    if (!requested && month && cardId) navigate(`/cartoes/${cardId}/fatura?mes=${month}`, { replace: true })
  }, [requested, month, cardId, navigate])
  const invoice = useApiResource(`cards:invoice:${cardId}:${month}`, () =>
    month ? gateway.getCardInvoice(cardId, month) : new Promise<CardInvoiceDetail>(() => undefined),
  )

  const card = cards.data?.find((item) => item.id === cardId)
  const active = (cards.data ?? []).filter((item) => !item.archived)
  const detail = month === undefined ? undefined : invoice.data

  function toggleSort(key: SortKey) {
    setSort((current) =>
      current.key === key
        ? { key, direction: current.direction === 'ascending' ? 'descending' : 'ascending' }
        : { key, direction: key === 'description' ? 'ascending' : 'descending' },
    )
  }

  const sortOf = (key: SortKey) => ({
    direction: sort.key === key ? sort.direction : ('none' as const),
    onToggle: () => toggleSort(key),
  })

  const columns: TableColumn<CardInvoicePurchase>[] = [
    { key: 'registered', header: 'Lançada em', sort: sortOf('registered'), render: (purchase) => registeredFormat.format(purchase.registeredAt) },
    { key: 'date', header: 'Data da compra', sort: sortOf('purchase'), render: (purchase) => shortDate.format(purchase.date) },
    { key: 'description', header: 'Compra', sort: sortOf('description'), render: (purchase) => purchase.description },
    {
      key: 'installment',
      header: 'Parcela',
      render: (purchase) =>
        purchase.installmentCount > 1 ? `${purchase.installmentNumber}/${purchase.installmentCount}` : 'À vista',
    },
    { key: 'amount', header: 'Valor', align: 'end', sort: sortOf('amount'), render: (purchase) => formatBrl(purchase.amountCents) },
  ]

  function openInvoice(targetCard: string, targetMonth: string) {
    setAsking(false)
    setNotice(undefined)
    setActionError(undefined)
    navigate(`/cartoes/${targetCard}/fatura?mes=${targetMonth}`)
  }

  async function change(paid: boolean) {
    if (!card || !month) return
    setBusy(true)
    setNotice(undefined)
    setActionError(undefined)
    try {
      if (paid) await gateway.payCardInvoice(card.id, month)
      else await gateway.unpayCardInvoice(card.id, month)
      setAsking(false)
      const label = formatReferenceMonth(month)
      setNotice(
        paid
          ? `Fatura de ${label} do cartão ${card.name} marcada como paga.`
          : `Pagamento da fatura de ${label} do cartão ${card.name} desfeito.`,
      )
      invoice.reload()
      summaries.reload()
    } catch (error) {
      setActionError(toFailure(error).message)
    } finally {
      setBusy(false)
    }
  }

  async function save(request: CardRequest) {
    if (!card) return
    await gateway.updateCard(card.id, request)
    setEditing(false)
    setNotice(`Cartão ${request.name} atualizado.`)
    cards.reload()
    invoice.reload()
  }

  async function setArchived(target: Card, archive: boolean) {
    setBusy(true)
    setNotice(undefined)
    setActionError(undefined)
    try {
      if (archive) await gateway.archiveCard(target.id)
      else await gateway.unarchiveCard(target.id)
      setNotice(archive ? `Cartão ${target.name} arquivado. As compras dele continuam no histórico.` : `Cartão ${target.name} reativado.`)
      cards.reload()
    } catch (error) {
      setActionError(toFailure(error).message)
    } finally {
      setBusy(false)
    }
  }

  if (cards.failure) {
    return (
      <Panel>
        <ErrorMessage failure={cards.failure} onRetry={cards.reload} />
      </Panel>
    )
  }
  if (cards.data && !card) {
    return (
      <div className="flex flex-col gap-4">
        <Alert tone="error">Cartão não encontrado.</Alert>
        <Link to="/cartoes" className="text-sm font-medium text-primary underline underline-offset-2">
          Voltar para Cartões
        </Link>
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Fatura do cartão"
        description="Veja e pague as faturas de cada cartão, mês a mês."
        actions={
          card && (
            <div className="flex flex-wrap gap-2">
              {!card.archived && (
                <Button variant="secondary" icon={<Pencil aria-hidden="true" />} onClick={() => setEditing(true)}>
                  Editar cartão
                </Button>
              )}
              <Button
                variant="secondary"
                icon={<Archive aria-hidden="true" />}
                disabled={busy}
                onClick={() => setArchived(card, !card.archived)}
              >
                {card.archived ? 'Reativar cartão' : 'Arquivar cartão'}
              </Button>
              <Link to="/cartoes" className={buttonVariants({ variant: 'ghost' })}>
                Todos os cartões
              </Link>
            </div>
          )
        }
      />

      <div role="status" className="empty:sr-only">
        {notice && <Alert tone="success">{notice}</Alert>}
      </div>
      <div role="alert" className="empty:sr-only">
        {actionError && <Alert tone="error">{actionError}</Alert>}
      </div>

      {editing && card && (
        <DetailsModal title="Editar cartão" subtitle={card.name} onClose={() => setEditing(false)}>
          <CardForm key={card.id} card={card} onSubmit={save} onCancel={() => setEditing(false)} />
        </DetailsModal>
      )}

      <nav aria-label="Cartões" className="flex flex-wrap gap-2">
        {active.map((item) => (
          <Button
            key={item.id}
            variant={item.id === cardId ? 'primary' : 'secondary'}
            aria-current={item.id === cardId ? 'page' : undefined}
            onClick={() => month && openInvoice(item.id, month)}
          >
            {cardLabel(item)}
          </Button>
        ))}
        {card?.archived && <Button variant="primary" aria-current="page">{cardLabel(card)} (arquivado)</Button>}
      </nav>

      {month && (
        <div className="flex items-center gap-2">
          <Button
            variant="secondary"
            aria-label="Fatura do mês anterior"
            icon={<ChevronLeft aria-hidden="true" />}
            onClick={() => openInvoice(cardId, addMonths(month, -1))}
          />
          <h2 className="min-w-44 text-center text-lg font-semibold" aria-live="polite">
            {formatReferenceMonth(month)}
          </h2>
          <Button
            variant="secondary"
            aria-label="Fatura do próximo mês"
            icon={<ChevronRight aria-hidden="true" />}
            onClick={() => openInvoice(cardId, addMonths(month, 1))}
          />
        </div>
      )}

      {invoice.failure ? (
        <Panel>
          <ErrorMessage failure={invoice.failure} onRetry={invoice.reload} />
        </Panel>
      ) : !detail || !card ? (
        <p className="text-sm text-muted-foreground" role="status">
          Carregando fatura…
        </p>
      ) : (
        <div className="grid gap-4 lg:grid-cols-[320px_1fr]">
          <Panel>
            <div className="flex flex-col gap-3">
              <span className={`w-fit rounded-full px-2.5 py-0.5 text-xs font-bold ${statusStyles[detail.status]}`}>
                {statusLabels[detail.status]}
              </span>
              <div>
                <p className="text-xs text-muted-foreground">
                  Total da fatura · {detail.purchases.length} {detail.purchases.length === 1 ? 'compra' : 'compras'}
                </p>
                <p className="text-3xl font-bold">{formatBrl(detail.amountCents)}</p>
              </div>
              {detail.status === 'PAID' ? (
                <Button variant="secondary" disabled={busy} onClick={() => change(false)}>
                  Desfazer pagamento
                </Button>
              ) : asking ? (
                <div className="flex flex-col gap-2 text-sm">
                  <span>Marcar a fatura como paga?</span>
                  <div className="flex gap-2">
                    <Button disabled={busy} onClick={() => change(true)}>
                      Confirmar
                    </Button>
                    <Button variant="ghost" onClick={() => setAsking(false)}>
                      Cancelar
                    </Button>
                  </div>
                </div>
              ) : (
                <Button disabled={detail.purchases.length === 0} onClick={() => setAsking(true)}>
                  Pagar fatura
                </Button>
              )}
              <dl className="grid grid-cols-2 gap-3 text-xs text-muted-foreground">
                <div>
                  <dt>Fecha em</dt>
                  <dd className="text-sm font-semibold text-foreground">
                    <time dateTime={toIsoDate(detail.closingDate)}>{dateFormat.format(detail.closingDate)}</time>
                  </dd>
                </div>
                <div>
                  <dt>Vence em</dt>
                  <dd className="text-sm font-semibold text-foreground">
                    <time dateTime={toIsoDate(detail.dueDate)}>{dateFormat.format(detail.dueDate)}</time>
                  </dd>
                </div>
              </dl>
              <p className="text-xs text-muted-foreground">
                {cardBrandLabels[card.brand]} · fecha dia {card.closingDay} · vence dia {card.dueDay}. Pagar a fatura
                marca as parcelas como pagas; o mesmo aparece na Planilha.
              </p>
            </div>
          </Panel>
          <Panel heading="Compras">
            <p className="mb-3 text-xs text-muted-foreground">
              Ordenado por {sortLabels[sort.key]} ({sort.direction === 'ascending' ? '↑' : '↓'}). Clique no título de uma
              coluna para trocar.
            </p>
            <Table
              caption={`Compras da fatura de ${formatReferenceMonth(detail.month)} do ${card.name}`}
              columns={columns}
              rows={sortPurchases(detail.purchases, sort)}
              rowKey={(purchase) => `${purchase.expenseId}:${purchase.installmentNumber}`}
              emptyMessage="Nenhuma compra nesta fatura."
            />
          </Panel>
        </div>
      )}
    </div>
  )
}
