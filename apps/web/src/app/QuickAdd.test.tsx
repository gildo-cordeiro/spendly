import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../auth/AuthProvider'
import { signedInSession } from '../test/fakeAuth'
import { ExpensesGatewayContext } from '../pages/expenses/expensesGateway'
import { fakeExpensesGateway, food } from '../test/fakeExpenses'
import { QuickAdd } from './QuickAdd'

function renderQuickAdd(gateway = fakeExpensesGateway(), onSaved = vi.fn()) {
  render(
    <AuthProvider session={signedInSession()}>
      <MemoryRouter>
        <ExpensesGatewayContext value={gateway}>
          <QuickAdd onSaved={onSaved} />
        </ExpensesGatewayContext>
      </MemoryRouter>
    </AuthProvider>,
  )
  return { gateway, onSaved }
}

describe('QuickAdd', () => {
  it('abre as opções de despesa e receita pelo botão +', () => {
    renderQuickAdd()
    const button = screen.getByRole('button', { name: 'Adicionar' })
    expect(button.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(button)
    expect(screen.getByRole('button', { name: 'Fechar' }).getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByRole('button', { name: 'Receita' })).toBeTruthy()
    expect(screen.getByRole('button', { name: 'Despesa' })).toBeTruthy()
  })

  it('lança uma receita fixa com categoria de receita', async () => {
    const { gateway, onSaved } = renderQuickAdd()
    fireEvent.click(screen.getByRole('button', { name: 'Adicionar' }))
    fireEvent.click(screen.getByRole('button', { name: 'Receita' }))

    const form = await screen.findByRole('form', { name: 'Nova receita' })
    expect(gateway.listCategories).toHaveBeenCalledWith(false, 'INCOME')
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Salário' } })
    fireEvent.change(within(form).getByLabelText('Valor'), { target: { value: '500000' } })
    fireEvent.change(within(form).getByLabelText('Categoria'), { target: { value: food.id } })
    fireEvent.click(within(form).getByLabelText(/Receita fixa/))
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar receita' }))

    await waitFor(() =>
      expect(gateway.createIncome).toHaveBeenCalledWith(
        expect.objectContaining({ description: 'Salário', amountCents: 500000, categoryId: food.id, recurring: true }),
      ),
    )
    await waitFor(() => expect(onSaved).toHaveBeenCalled())
    expect(await screen.findByText('Receita cadastrada.')).toBeTruthy()
  })

  it('abre o formulário de despesa', async () => {
    const { gateway } = renderQuickAdd()
    fireEvent.click(screen.getByRole('button', { name: 'Adicionar' }))
    fireEvent.click(screen.getByRole('button', { name: 'Despesa' }))

    expect(await screen.findByRole('form', { name: 'Nova despesa' })).toBeTruthy()
    expect(gateway.listCategories).toHaveBeenCalledWith(false, 'EXPENSE')
  })
})
