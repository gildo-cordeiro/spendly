import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { budget2026, fakeExpensesGateway, food, plan, salary } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { PlanningPage } from './PlanningPage'

function renderPage(gateway = fakeExpensesGateway()) {
  const router = createMemoryRouter([{ path: '/planejamento', element: <PlanningPage /> }], {
    initialEntries: ['/planejamento?mes=2026-12'],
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

function card(name: string) {
  return screen.getByRole('heading', { name }).closest('section') ?? screen.getByRole('heading', { name }).parentElement!
}

describe('planejamento', () => {
  it('sem orçamento nem planejamento mostra os campos vazios e só oferece salvar e repetir', async () => {
    const gateway = renderPage()
    expect(await screen.findByText('Informe a renda para ver os indicadores de cada grupo.')).toBeTruthy()
    expect(gateway.monthlyPlan).toHaveBeenCalledWith('2026-12')
    expect(gateway.budget).toHaveBeenCalledWith('2026-12')
    expect(screen.queryByRole('button', { name: 'Remover orçamento' })).toBeNull()
    expect(screen.queryByRole('button', { name: 'Remover planejamento' })).toBeNull()
    expect(gateway.listIncomes).not.toHaveBeenCalled()
  })

  it('salva o orçamento em centavos e avisa', async () => {
    const gateway = renderPage()
    await screen.findByText('Orçamento do mês')
    fireEvent.change(screen.getByLabelText('Orçamento'), { target: { value: '400000' } })
    fireEvent.click(screen.getByRole('button', { name: 'Salvar orçamento' }))
    await waitFor(() => expect(gateway.setBudget).toHaveBeenCalledWith('2026-12', 400000))
    expect(await screen.findByText('Orçamento salvo.')).toBeTruthy()
  })

  it('mostra o orçamento existente e permite remover', async () => {
    const gateway = renderPage(fakeExpensesGateway({ budget: vi.fn(async () => budget2026) }))
    expect((await screen.findByLabelText('Orçamento') as HTMLInputElement).value).toBe('4.000,00')
    fireEvent.click(screen.getByRole('button', { name: 'Remover orçamento' }))
    await waitFor(() => expect(gateway.deleteBudget).toHaveBeenCalledWith('2026-12'))
  })

  it('envia os percentuais em pontos-base e mostra os indicadores da API', async () => {
    const gateway = renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => plan()) }))
    const list = await screen.findByRole('list', { name: 'Indicadores do 50/30/20' })
    expect(within(list).getAllByRole('listitem')).toHaveLength(3)
    expect(within(list).getByLabelText(/Desejos.*acima do planejado/)).toBeTruthy()

    fireEvent.change(screen.getByLabelText('Necessidades (%)'), { target: { value: '60' } })
    fireEvent.change(screen.getByLabelText('Desejos (%)'), { target: { value: '25' } })
    fireEvent.change(screen.getByLabelText('Poupança (%)'), { target: { value: '15' } })
    fireEvent.click(screen.getByRole('button', { name: 'Salvar planejamento' }))
    await waitFor(() =>
      expect(gateway.setMonthlyPlan).toHaveBeenCalledWith('2026-12', {
        incomeCents: 500000,
        needsBasisPoints: 6000,
        wantsBasisPoints: 2500,
        savingsBasisPoints: 1500,
      }),
    )
  })

  it('não deixa salvar o planejamento com percentual inválido', async () => {
    renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => plan()) }))
    await screen.findByRole('list', { name: 'Indicadores do 50/30/20' })
    fireEvent.change(screen.getByLabelText('Necessidades (%)'), { target: { value: 'abc' } })
    expect(screen.getByRole('button', { name: 'Salvar planejamento' })).toHaveProperty('disabled', true)
  })

  it('mostra o erro da API quando a ação falha', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({
        repeatPreviousBudget: vi.fn(async () => {
          throw new ApiError({ kind: 'request', message: 'Não há orçamento anterior.', code: 'NO_PREVIOUS_BUDGET' })
        }),
      }),
    )
    await screen.findByText('Orçamento do mês')
    fireEvent.click(within(card('Orçamento do mês')).getByRole('button', { name: 'Repetir do mês anterior' }))
    expect((await screen.findByRole('alert')).textContent).toContain('Não há orçamento anterior.')
    expect(gateway.repeatPreviousBudget).toHaveBeenCalledWith('2026-12')
  })

  it('liga o controle de receitas', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByLabelText(/Controlar receitas/))
    await waitFor(() => expect(gateway.setIncomeTracking).toHaveBeenCalledWith(true))
    expect(await screen.findByText('Controle de receitas ligado.')).toBeTruthy()
  })

  it('com o controle ligado lista, cria, edita e exclui receitas', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({
        incomeTrackingEnabled: vi.fn(async () => true),
        listIncomes: vi.fn(async () => [salary]),
      }),
    )
    expect(await screen.findByText('Salário')).toBeTruthy()
    expect(gateway.listIncomes).toHaveBeenCalledWith('2026-12')

    fireEvent.click(screen.getByRole('button', { name: 'Nova receita' }))
    const form = screen.getByRole('form', { name: 'Nova receita' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Freela' } })
    fireEvent.change(within(form).getByLabelText('Valor'), { target: { value: '150000' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar receita' }))
    await waitFor(() =>
      expect(gateway.createIncome).toHaveBeenCalledWith(
        expect.objectContaining({ description: 'Freela', amountCents: 150000, referenceMonth: '2026-12' }),
      ),
    )

    fireEvent.click(await screen.findByRole('button', { name: 'Editar Salário' }))
    const edit = screen.getByRole('form', { name: 'Editar receita' })
    fireEvent.change(within(edit).getByLabelText('Valor'), { target: { value: '520000' } })
    fireEvent.click(within(edit).getByRole('button', { name: 'Salvar receita' }))
    await waitFor(() =>
      expect(gateway.updateIncome).toHaveBeenCalledWith('i-1', expect.objectContaining({ description: 'Salário', amountCents: 520000 })),
    )

    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Salário' }))
    await waitFor(() => expect(gateway.deleteIncome).toHaveBeenCalledWith('i-1'))
  })

  it('mantém o formulário de receita aberto quando a API recusa', async () => {
    renderPage(
      fakeExpensesGateway({
        incomeTrackingEnabled: vi.fn(async () => true),
        createIncome: vi.fn(async () => {
          throw new ApiError({ kind: 'request', message: 'Receita inválida.', code: 'VALIDATION_FAILED' })
        }),
      }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Nova receita' }))
    const form = screen.getByRole('form', { name: 'Nova receita' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Freela' } })
    fireEvent.change(within(form).getByLabelText('Valor'), { target: { value: '1000' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar receita' }))
    expect((await screen.findByRole('alert')).textContent).toContain('Receita inválida.')
    expect(screen.getByRole('form', { name: 'Nova receita' })).toBeTruthy()
  })

  it('reclassifica a categoria de grupo', async () => {
    const gateway = renderPage()
    const select = await screen.findByLabelText('Alimentação')
    fireEvent.change(select, { target: { value: 'WANTS' } })
    await waitFor(() =>
      expect(gateway.updateCategory).toHaveBeenCalledWith(food.id, expect.objectContaining({ budgetGroup: 'WANTS', name: food.name })),
    )
  })

  it('mostra erro de carregamento com opção de tentar de novo', async () => {
    renderPage(
      fakeExpensesGateway({
        budget: vi.fn(async () => {
          throw new ApiError({ kind: 'network', message: 'Sem conexão.' })
        }),
      }),
    )
    expect(await screen.findByText(/Sem conexão/)).toBeTruthy()
  })
})
