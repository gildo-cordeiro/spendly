import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { formatBrl } from '../../lib/money'
import { fakeExpensesGateway, food, installmentSchedule, summary, transport } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { InstallmentSchedulePage } from './InstallmentSchedulePage'

function renderPage(gateway = fakeExpensesGateway()) {
  const router = createMemoryRouter([{ path: '/parcelas', element: <InstallmentSchedulePage /> }], {
    initialEntries: ['/parcelas?mes=2026-12'],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

function text(element: HTMLElement) {
  return element.textContent?.replace(/\s+/g, ' ')
}

describe('InstallmentSchedulePage', () => {
  it('mostra o erro dos compromissos sem esconder o cronograma de parcelas', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => Promise.reject(new ApiError({ kind: 'network', message: 'Sem conexão.' }))) }))
    expect(await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })).toBeTruthy()
    expect(screen.queryByRole('region', { name: /Compromissos de/ })).toBeNull()
  })

  it('mostra os compromissos do próximo mês e abre os detalhes', async () => {
    const commitments = summary({
      nextMonth: '2027-01',
      committedCents: 210000,
      nextMonthInstallments: {
        totalCents: 60000,
        purchases: [
          {
            expenseId: 'e-3',
            description: 'Celular',
            category: transport,
            amountCents: 60000,
            dueDate: new Date(2027, 0, 10),
            nextNumber: 6,
            installmentCount: 10,
            paidCount: 5,
            remainingCount: 4,
          },
        ],
      },
      nextMonthRecurring: {
        totalCents: 150000,
        items: [{ id: 'r-1', description: 'Aluguel', category: food, amountCents: 150000, dueDate: new Date(2027, 0, 5) }],
      },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => commitments) }))

    const card = await screen.findByRole('region', { name: 'Compromissos de janeiro de 2027' })
    expect(text(card)).toContain('Total comprometido (previsão)R$ 2.100,00')
    expect(text(card)).toContain('1 compra parcelada prevista')
    expect(text(card)).toContain('1 despesa recorrente prevista')
    expect(within(card).getByText('R$ 600,00')).toBeTruthy()
    expect(within(card).getByText('R$ 1.500,00')).toBeTruthy()
    expect(within(card).queryByText('Celular')).toBeNull()

    const buttons = within(card).getAllByRole('button', { name: /Ver detalhes/ })
    fireEvent.click(buttons[0])

    const installments = await screen.findByRole('dialog')
    expect(within(installments).getByText('Celular')).toBeTruthy()
    expect(text(installments)).toContain('5/10 pagas')
    expect(text(installments)).toContain('6ª parcela')
    expect(within(installments).getByRole('progressbar', { name: /5 de 10 parcelas pagas/ })).toBeTruthy()
    fireEvent.click(within(installments).getByRole('button', { name: 'Fechar' }))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())

    fireEvent.click(within(card).getAllByRole('button', { name: /Ver detalhes/ })[1])
    expect(within(await screen.findByRole('dialog')).getByText('Aluguel')).toBeTruthy()
  })

  it('avisa quando não há compromissos no próximo mês', async () => {
    renderPage()

    const card = await screen.findByRole('region', { name: /Compromissos de/ })
    expect(text(card)).toContain('Nenhuma parcela prevista')
    expect(text(card)).toContain('Nenhuma despesa fixa prevista')
  })

  it('mostra o total do mês e quanto cai no mês seguinte', async () => {
    const gateway = renderPage()
    expect(await screen.findByText('2 acabam · março de 2027 cai para R$ 0,00')).toBeTruthy()
    expect(screen.getAllByText('R$ 250,00')).toHaveLength(2)
    expect(gateway.installmentSchedule).toHaveBeenCalledWith(12)
  })

  it('mostra todas as parcelas do mês com a compra, o cartão e o que falta pagar', async () => {
    renderPage()
    const table = await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })
    expect(within(table).getAllByRole('row')).toHaveLength(3)
    expect(within(table).getByText('Celular')).toBeTruthy()
    expect(within(table).getByText('R$ 500,00')).toBeTruthy()
    expect(within(table).getAllByText('Fevereiro de 2027').length).toBeGreaterThan(0)
  })

  it('separa por cartão e por compras sem cartão', async () => {
    renderPage()
    await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })
    fireEvent.click(screen.getByRole('button', { name: /Nubank/ }))
    const table = screen.getByRole('table', { name: 'Compras de fevereiro de 2027' })
    expect(within(table).getByText('Celular')).toBeTruthy()
    expect(within(table).queryByText('Cadeira')).toBeNull()
    expect(screen.getByText('1 acaba · março de 2027 cai para R$ 0,00')).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: /Sem cartão/ }))
    expect(within(screen.getByRole('table')).getByText('Cadeira')).toBeTruthy()
  })

  it('escolhe o mês na barra do gráfico', async () => {
    renderPage()
    fireEvent.click(await screen.findByRole('button', { name: `Janeiro de 2027: ${formatBrl(35000)}` }))
    const table = await screen.findByRole('table', { name: 'Compras de janeiro de 2027' })
    expect(within(table).getByText('R$ 300,00')).toBeTruthy()
  })

  it('filtra só as que acabam no mês', async () => {
    renderPage()
    fireEvent.click(await screen.findByRole('button', { name: `Janeiro de 2027: ${formatBrl(35000)}` }))
    fireEvent.click(screen.getByRole('checkbox', { name: 'Só as que acabam' }))
    expect(await screen.findByText('Nenhuma parcela vence neste mês.')).toBeTruthy()
  })

  it('troca o período e pede de novo à API', async () => {
    const gateway = renderPage()
    await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })
    fireEvent.click(screen.getByRole('button', { name: 'Tudo' }))
    await waitFor(() => expect(gateway.installmentSchedule).toHaveBeenLastCalledWith(undefined))
  })

  it('avisa quando não há compras parceladas em aberto', async () => {
    renderPage(
      fakeExpensesGateway({
        installmentSchedule: async () => installmentSchedule({ purchases: [] }),
      }),
    )
    expect(await screen.findByText('Nenhuma compra parcelada em aberto.')).toBeTruthy()
  })

  it('ordena a tabela pelo cabeçalho clicado', async () => {
    renderPage()
    const table = await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })
    const names = () => within(table).getAllByRole('row').slice(1).map((row) => row.textContent ?? '')
    expect(names()[0]).toContain('Celular')
    fireEvent.click(within(table).getByRole('button', { name: 'Compra' }))
    expect(names()[0]).toContain('Cadeira')
  })

  it('mostra o erro e tenta de novo', async () => {
    const gateway = fakeExpensesGateway()
    vi.mocked(gateway.installmentSchedule).mockRejectedValueOnce(
      new ApiError({ kind: 'network', message: 'Sem conexão.' }),
    )
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Tentar de novo' }))
    expect(await screen.findByRole('table', { name: 'Compras de fevereiro de 2027' })).toBeTruthy()
  })
})
