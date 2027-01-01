import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, nubank } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { CardInvoicePage } from './CardInvoicePage'

function renderPage(gateway = fakeExpensesGateway(), url = `/cartoes/${nubank.id}/fatura?mes=2027-01`) {
  const router = createMemoryRouter([{ path: '/cartoes/:cardId/fatura', element: <CardInvoicePage /> }], {
    initialEntries: [url],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return { gateway, router }
}

describe('CardInvoicePage', () => {
  it('mostra situação, fechamento, vencimento, total e todas as compras', async () => {
    const { gateway } = renderPage()
    expect(await screen.findByText('Fechada')).toBeTruthy()
    expect(gateway.getCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01')
    expect(screen.getByText('Janeiro de 2027')).toBeTruthy()
    expect(screen.getByText(/R\$\s*1\.842,30/)).toBeTruthy()
    expect(screen.getByText('25/12/2026')).toBeTruthy()
    expect(screen.getByText('05/01/2027')).toBeTruthy()
    const table = screen.getByRole('table')
    expect(within(table).getByText('Celular')).toBeTruthy()
    expect(within(table).getByText('2/10')).toBeTruthy()
    expect(within(table).getByText('À vista')).toBeTruthy()
  })

  it('abre ordenada pela data de lançamento e troca a ordem pelos títulos das colunas', async () => {
    renderPage()
    const table = await screen.findByRole('table')
    const names = () => within(table).getAllByRole('row').slice(1).map((row) => within(row).getAllByRole('cell')[2].textContent)
    expect(names()).toEqual(['Mercado', 'Celular'])
    expect(within(table).getByRole('columnheader', { name: /Lançada em/ }).getAttribute('aria-sort')).toBe('descending')

    fireEvent.click(within(table).getByRole('button', { name: 'Lançada em' }))
    expect(names()).toEqual(['Celular', 'Mercado'])

    fireEvent.click(within(table).getByRole('button', { name: 'Valor' }))
    expect(names()).toEqual(['Celular', 'Mercado'])
    fireEvent.click(within(table).getByRole('button', { name: 'Valor' }))
    expect(names()).toEqual(['Mercado', 'Celular'])

    fireEvent.click(within(table).getByRole('button', { name: 'Compra' }))
    expect(names()).toEqual(['Celular', 'Mercado'])
  })

  it('troca de mês pelas setas', async () => {
    const { gateway, router } = renderPage()
    await screen.findByText('Fechada')
    fireEvent.click(screen.getByRole('button', { name: 'Fatura do próximo mês' }))
    await waitFor(() => expect(gateway.getCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-02'))
    expect(router.state.location.search).toBe('?mes=2027-02')
    fireEvent.click(screen.getByRole('button', { name: 'Fatura do mês anterior' }))
    await waitFor(() => expect(router.state.location.search).toBe('?mes=2027-01'))
  })

  it('sem mês na rota abre na primeira fatura não paga do cartão', async () => {
    const { gateway } = renderPage(fakeExpensesGateway(), `/cartoes/${nubank.id}/fatura`)
    await screen.findByText('Fechada')
    expect(gateway.getCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01')
  })

  it('marca como paga depois de confirmar', async () => {
    const { gateway } = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Pagar fatura' }))
    expect(gateway.payCardInvoice).not.toHaveBeenCalled()
    fireEvent.click(await screen.findByRole('button', { name: 'Confirmar' }))
    await waitFor(() => expect(gateway.payCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01'))
    expect(await screen.findByText(/marcada como paga/)).toBeTruthy()
  })

  it('desfaz o pagamento de uma fatura paga', async () => {
    const base = fakeExpensesGateway()
    const gateway = fakeExpensesGateway({
      getCardInvoice: vi.fn(async (cardId, month) => ({ ...(await base.getCardInvoice(cardId, month)), status: 'PAID' as const })),
    })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Desfazer pagamento' }))
    await waitFor(() => expect(gateway.unpayCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01'))
    expect(await screen.findByText(/desfeito/)).toBeTruthy()
  })

  it('arquiva o cartão pela própria tela', async () => {
    const { gateway } = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Arquivar cartão' }))
    await waitFor(() => expect(gateway.archiveCard).toHaveBeenCalledWith(nubank.id))
    expect(await screen.findByText(/Cartão Nubank arquivado/)).toBeTruthy()
  })

  it('edita o cartão em um modal', async () => {
    const { gateway } = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Editar cartão' }))
    const form = await screen.findByRole('form', { name: 'Editar cartão' })
    fireEvent.change(within(form).getByLabelText('Dia de vencimento'), { target: { value: '17' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar cartão' }))
    await waitFor(() => expect(gateway.updateCard).toHaveBeenCalled())
    expect(await screen.findByText('Cartão Nubank atualizado.')).toBeTruthy()
  })

  it('avisa quando o cartão não existe', async () => {
    renderPage(fakeExpensesGateway(), '/cartoes/outro/fatura?mes=2027-01')
    expect(await screen.findByText('Cartão não encontrado.')).toBeTruthy()
  })
})
