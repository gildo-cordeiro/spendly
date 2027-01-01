import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, nubank } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { CardsPage } from './CardsPage'
import { chooseOption } from '../../test/select'

function renderPage(gateway = fakeExpensesGateway()) {
  const router = createMemoryRouter([{ path: '/cartoes', element: <CardsPage /> }], { initialEntries: ['/cartoes'] })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

describe('CardsPage', () => {
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['Date'], now: new Date(2027, 0, 10, 12) })
  })

  afterEach(() => {
    vi.useRealTimers()
  })

  it('lista os cartões com fechamento e vencimento', async () => {
    renderPage()
    expect(await screen.findByText('Nubank •••• 1234')).toBeTruthy()
    expect(screen.getByText('Mastercard · fecha dia 25 · vence dia 5')).toBeTruthy()
  })

  it('valida e cadastra um cartão', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Novo cartão' }))
    const form = await screen.findByRole('form', { name: 'Novo cartão' })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar cartão' }))
    expect(within(form).getByText('Informe o apelido.')).toBeTruthy()
    expect(within(form).getByText('Escolha a bandeira.')).toBeTruthy()
    expect(gateway.createCard).not.toHaveBeenCalled()

    fireEvent.change(within(form).getByLabelText('Apelido'), { target: { value: ' Inter ' } })
    await chooseOption(within(form).getByLabelText('Bandeira'), 'VISA')
    fireEvent.change(within(form).getByLabelText('Dia de fechamento'), { target: { value: '10' } })
    fireEvent.change(within(form).getByLabelText('Dia de vencimento'), { target: { value: '17' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar cartão' }))

    expect(await screen.findByText('Cartão Inter criado.')).toBeTruthy()
    expect(gateway.createCard).toHaveBeenCalledWith({
      name: 'Inter',
      brand: 'VISA',
      lastDigits: undefined,
      color: '#5275D8',
      closingDay: 10,
      dueDay: 17,
    })
  })

  it('mostra o erro de nome repetido no campo', async () => {
    const createCard = vi
      .fn()
      .mockRejectedValue(new ApiError({ kind: 'request', message: 'Já existe um cartão ativo com este nome.', code: 'CARD_NAME_TAKEN' }))
    renderPage(fakeExpensesGateway({ createCard }))
    fireEvent.click(await screen.findByRole('button', { name: 'Novo cartão' }))
    const form = await screen.findByRole('form', { name: 'Novo cartão' })
    fireEvent.change(within(form).getByLabelText('Apelido'), { target: { value: 'Nubank' } })
    await chooseOption(within(form).getByLabelText('Bandeira'), 'ELO')
    fireEvent.change(within(form).getByLabelText('Dia de fechamento'), { target: { value: '10' } })
    fireEvent.change(within(form).getByLabelText('Dia de vencimento'), { target: { value: '17' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar cartão' }))
    expect(await within(form).findByText('Já existe um cartão ativo com este nome.')).toBeTruthy()
  })

  it('leva cada cartão ativo para a tela da fatura', async () => {
    renderPage()
    const link = await screen.findByRole('link', { name: 'Ver faturas do Nubank' })
    expect(link.getAttribute('href')).toBe(`/cartoes/${nubank.id}/fatura`)
    expect(screen.queryByRole('button', { name: 'Arquivar Nubank' })).toBeNull()
  })

  it('reativa um cartão arquivado', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({ listCards: vi.fn(async () => [{ ...nubank, archived: true }]) }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Reativar Nubank' }))
    await waitFor(() => expect(gateway.unarchiveCard).toHaveBeenCalledWith(nubank.id))
    expect(await screen.findByText(/Cartão Nubank reativado/)).toBeTruthy()
  })

  it('mostra a fatura em aberto ao lado do cartão e marca como paga após confirmar', async () => {
    const gateway = renderPage()
    expect(await screen.findByText(/Fatura de/)).toBeTruthy()
    expect(screen.getByText(/R\$\s*1\.842,30/)).toBeTruthy()
    fireEvent.click(await screen.findByRole('button', { name: /Pagar fatura de Janeiro de 2027 do Nubank/ }))
    expect(gateway.payCardInvoice).not.toHaveBeenCalled()
    fireEvent.click(await screen.findByRole('button', { name: 'Confirmar' }))
    await waitFor(() => expect(gateway.payCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01'))
    expect(await screen.findByText(/marcada como paga/)).toBeTruthy()
  })

  it('mostra a fatura paga com Desfazer', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({
        listCardInvoices: vi.fn(async () => [
          { cardId: nubank.id, month: '2027-01', dueDate: new Date(2027, 0, 5), amountCents: 56000, paid: true },
        ]),
      }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Desfazer' }))
    await waitFor(() => expect(gateway.unpayCardInvoice).toHaveBeenCalledWith(nubank.id, '2027-01'))
    expect(await screen.findByText(/desfeito/)).toBeTruthy()
  })

  it('mostra só a fatura do mês e as vencidas em aberto', async () => {
    renderPage(
      fakeExpensesGateway({
        listCardInvoices: vi.fn(async () => [
          { cardId: nubank.id, month: '2026-11', dueDate: new Date(2026, 10, 5), amountCents: 11100, paid: false },
          { cardId: nubank.id, month: '2026-12', dueDate: new Date(2026, 11, 5), amountCents: 22200, paid: true },
          { cardId: nubank.id, month: '2027-01', dueDate: new Date(2027, 0, 5), amountCents: 33300, paid: true },
          { cardId: nubank.id, month: '2027-02', dueDate: new Date(2027, 1, 5), amountCents: 44400, paid: false },
        ]),
      }),
    )
    expect(await screen.findByText(/R\$\s*111,00/)).toBeTruthy()
    expect(screen.getByText(/R\$\s*333,00/)).toBeTruthy()
    expect(screen.queryByText(/R\$\s*222,00/)).toBeNull()
    expect(screen.queryByText(/R\$\s*444,00/)).toBeNull()
  })
})
