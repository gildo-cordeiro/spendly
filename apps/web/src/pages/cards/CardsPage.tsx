import type { Card, CardRequest } from '@spendly/api-client'
import { Archive, ArchiveArrowUp, CreditCard, Pencil, Plus } from 'lucide-react'
import { useState } from 'react'
import { Alert, Button, Card as Panel } from '../../components/ui'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { CardForm } from './CardForm'
import { cardBrandLabels, cardLabel } from './cardLabels'

type Editing = { mode: 'create' } | { mode: 'edit'; card: Card }

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })

export function CardsPage() {
  useDocumentTitle('Cartões')
  const gateway = useExpensesGateway()
  const [editing, setEditing] = useState<Editing>()
  const [notice, setNotice] = useState<string>()
  const [actionError, setActionError] = useState<string>()
  const [busyCard, setBusyCard] = useState<string>()
  const cards = useApiResource('cards:all', () => gateway.listCards(true))

  const sorted = [...(cards.data ?? [])].sort((a, b) => collator.compare(a.name, b.name))
  const active = sorted.filter((card) => !card.archived)
  const archived = sorted.filter((card) => card.archived)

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

  function renderRows(items: Card[]) {
    return (
      <ul className="-mx-2 flex flex-col">
        {items.map((card) => (
          <li key={card.id} className="flex items-center gap-3 rounded-xl px-2 py-2.5 hover:bg-secondary/50">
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
        <Panel className="animate-in border-accent/40 p-6 duration-300 fade-in slide-in-from-top-2">
          <CardForm
            key={editing.mode === 'edit' ? editing.card.id : 'new'}
            card={editing.mode === 'edit' ? editing.card : undefined}
            onSubmit={save}
            onCancel={() => setEditing(undefined)}
          />
        </Panel>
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
