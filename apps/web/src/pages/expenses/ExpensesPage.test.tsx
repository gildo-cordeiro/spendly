import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileContext, type ProfileState } from '../../profile/profileContext'
import { signedInSession } from '../../test/fakeAuth'
import { expense, fakeExpensesGateway, food, monthly, nubank, summary, tvInstallments } from '../../test/fakeExpenses'
import { ExpensesGatewayContext, type ExpensesGateway } from './expensesGateway'
import { ExpensesPage, pageSize } from './ExpensesPage'
import { chooseOption } from '../../test/select'

function renderPage(gateway = fakeExpensesGateway(), path = '/planilha?mes=2026-12') {
  const router = createMemoryRouter([{ path: '/planilha', element: <ExpensesPage /> }], { initialEntries: [path] })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

async function table() {
  return screen.findByRole('table', { name: 'Despesas de dezembro de 2026' })
}

function descriptions() {
  return screen
    .getAllByRole('row')
    .slice(1)
    .filter((row) => row.parentElement?.tagName === 'TBODY')
    .map((row) => within(row).getAllByRole('cell')[2]?.textContent)
}

describe('planilha de despesas', () => {
  it('mostra as despesas do mês com todas as colunas e os totais da API', async () => {
    const gateway = renderPage()

    const grid = await table()

    expect(gateway.listExpenses).toHaveBeenCalledWith('2026-12', {})
    expect(within(grid).getAllByRole('columnheader').map((th) => th.textContent?.replace(/[↑↓↕]/g, ''))).toEqual([
      '',
      'Data',
      'Descrição',
      'Categoria',
      'Forma de pagamento',
      'Valor total',
      'Parcela',
      'Valor do mês',
      'Status',
      'Responsável',
      'Ações',
    ])
    const tv = within(grid).getByRole('cell', { name: 'Televisão' }).closest('tr')
    expect(tv && within(tv).getAllByRole('cell').map((cell) => cell.textContent?.replace(/\s+/g, ' ')).slice(0, 11)).toEqual([
      '',
      '20/10/2026',
      'Televisão',
      'Transporte',
      'Crédito',
      'R$ 3.000,00',
      '3 de 3',
      'R$ 1.000,00',
      'Pendente',
      'Ana',
      '',
    ])
    expect(within(grid).getByRole('cell', { name: 'À vista' })).toBeTruthy()
    const totals = screen.getByRole('region', { name: 'Resumo do mês' })
    await within(totals).findByText('R$ 1.234,56')
    expect(within(totals).getByText('R$ 234,56')).toBeTruthy()
    expect(within(totals).getByText('R$ 1.000,00')).toBeTruthy()
  })

  it('mostra o estado vazio do mês', async () => {
    renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => []) }))

    expect(await screen.findByRole('cell', { name: 'Nenhuma despesa em dezembro de 2026.' })).toBeTruthy()
  })

  it('mostra o erro e tenta de novo', async () => {
    const listExpenses = vi
      .fn()
      .mockRejectedValueOnce(new ApiError({ kind: 'network', message: 'Sem conexão com o servidor.' }))
      .mockResolvedValue([monthly(expense())])
    renderPage(fakeExpensesGateway({ listExpenses }))

    const alert = await screen.findByText('Sem conexão com o servidor.')
    fireEvent.click(within(alert.parentElement ?? document.body).getByRole('button', { name: 'Tentar de novo' }))

    expect(await screen.findByRole('cell', { name: 'Mercado' })).toBeTruthy()
  })

  it('filtra por cartão e por despesas sem cartão', async () => {
    const gateway = renderPage()
    await table()

    await waitFor(() => expect(gateway.listCards).toHaveBeenCalled())
    await chooseOption(screen.getByLabelText('Cartão'), 'none')
    await waitFor(() => expect(gateway.listExpenses).toHaveBeenLastCalledWith('2026-12', { withoutCard: true }))

    await chooseOption(screen.getByLabelText('Forma de pagamento'), 'PIX')
    await waitFor(() => expect(gateway.listExpenses).toHaveBeenLastCalledWith('2026-12', { paymentMethod: 'PIX' }))
    expect(screen.getByLabelText('Cartão').hasAttribute('disabled')).toBe(true)
  })

  it('manda os filtros para a API e busca no texto do mês', async () => {
    const gateway = renderPage()
    await table()

    await chooseOption(screen.getByLabelText('Forma de pagamento'), 'CREDIT')

    await waitFor(() =>
      expect(gateway.listExpenses).toHaveBeenLastCalledWith('2026-12', { paymentMethod: 'CREDIT' }),
    )
    expect(gateway.monthlySummary).toHaveBeenLastCalledWith('2026-12')
    expect(await screen.findByText(/sem a busca e os filtros/)).toBeTruthy()

    fireEvent.change(screen.getByLabelText('Buscar'), { target: { value: 'televisao' } })

    await waitFor(() => expect(descriptions()).toEqual(['Televisão']))
  })

  it('soma o total dos filtrados e dos selecionados', async () => {
    renderPage()
    const grid = await table()

    const filteredRow = within(grid).getByRole('rowheader', { name: /Total · 2 despesas/ }).closest('tr')
    expect(filteredRow?.textContent?.replace(/\s/g, ' ')).toContain('R$ 3.234,50')
    expect(filteredRow?.textContent?.replace(/\s/g, ' ')).toContain('R$ 1.234,50')

    fireEvent.change(screen.getByLabelText('Buscar'), { target: { value: 'televisao' } })
    const searched = await within(grid).findByRole('rowheader', { name: /Total dos filtrados · 1 despesa$/ })
    expect(searched.closest('tr')?.textContent?.replace(/\s/g, ' ')).toContain('R$ 3.000,00')

    fireEvent.click(screen.getByLabelText('Selecionar Televisão'))
    const picked = await within(grid).findByRole('rowheader', { name: /Total dos selecionados · 1 despesa$/ })
    expect(picked.closest('tr')?.textContent?.replace(/\s/g, ' ')).toContain('R$ 1.000,00')
  })

  it('soma todas as despesas filtradas, não só as da página', async () => {
    const many = Array.from({ length: pageSize + 1 }, (_, index) =>
      monthly(expense({ id: `e-${index}`, description: `Despesa ${index}`, amountCents: 1000 })),
    )
    renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => many) }))
    const grid = await table()

    const total = await within(grid).findByRole('rowheader', { name: new RegExp(`Total · ${pageSize + 1} despesas`) })
    expect(total.closest('tr')?.textContent?.replace(/\s/g, ' ')).toContain(`R$ ${(pageSize + 1) * 10},00`)
  })

  it('filtra por status da parcela', async () => {
    renderPage()
    await table()

    await chooseOption(screen.getByLabelText('Status'), 'paid')

    expect(screen.getByRole('cell', { name: 'Nenhuma despesa com esses filtros.' })).toBeTruthy()
  })

  it('ordena pelo cabeçalho', async () => {
    renderPage()
    await table()
    expect(descriptions()).toEqual(['Televisão', 'Mercado'])

    fireEvent.click(screen.getByRole('button', { name: /Valor do mês/ }))
    expect(descriptions()).toEqual(['Mercado', 'Televisão'])
    expect(screen.getByRole('columnheader', { name: /Valor do mês/ }).getAttribute('aria-sort')).toBe('ascending')

    fireEvent.click(screen.getByRole('button', { name: /Valor do mês/ }))
    expect(descriptions()).toEqual(['Televisão', 'Mercado'])
  })

  it('pagina as despesas', async () => {
    const many = Array.from({ length: pageSize + 5 }, (_, index) =>
      monthly(expense({ id: `e-${index}`, description: `Despesa ${String(index).padStart(2, '0')}` })),
    )
    renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => many) }))
    await table()

    expect(descriptions()).toHaveLength(pageSize)
    expect(screen.getByText('Página 1 de 2')).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: 'Próxima' }))

    expect(descriptions()).toHaveLength(5)
    expect(screen.getByRole('button', { name: 'Próxima' })).toHaveProperty('disabled', true)
  })

  it('envia a observação digitada e mostra a observação na linha da despesa', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({
        listExpenses: vi.fn(async () => [
          monthly(expense({ id: 'e-note', description: 'Petlove Saúde', note: 'Renovar em dezembro' })),
        ]),
      }),
    )
    expect(await screen.findByText('Renovar em dezembro')).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Mercado' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '5000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')
    fireEvent.change(within(form).getByLabelText('Observação (opcional)'), { target: { value: '  Feira do mês  ' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    await waitFor(() => expect(gateway.createExpense).toHaveBeenCalledWith(expect.objectContaining({ note: 'Feira do mês' })))
  })

  it('mostra Já paguei ligado no Pix de data passada, deixa desmarcar e esconde no crédito', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Gás' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '2100' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    fireEvent.change(within(form).getByLabelText('Data da compra'), { target: { value: '2026-12-10' } })
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')

    const paid = within(form).getByRole('switch', { name: /Já paguei/ })
    expect(paid.getAttribute('aria-checked')).toBe('true')
    fireEvent.click(paid)
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))
    await waitFor(() => expect(gateway.createExpense).toHaveBeenCalledWith(expect.objectContaining({ paid: false })))

    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const second = await screen.findByRole('form', { name: 'Nova despesa' })
    await chooseOption(within(second).getByLabelText('Forma de pagamento'), 'CREDIT')
    expect(within(second).queryByRole('switch', { name: /Já paguei/ })).toBeNull()
  })

  it('valida e cadastra uma despesa parcelada', async () => {
    const gateway = renderPage()
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(within(form).getByText('Informe a descrição.')).toBeTruthy()
    expect(within(form).getByText('Informe um valor maior que zero.')).toBeTruthy()
    expect(gateway.createExpense).not.toHaveBeenCalled()

    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: ' Geladeira ' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '250000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'CREDIT')
    fireEvent.change(within(form).getByLabelText('Data da compra'), { target: { value: '2026-12-10' } })
    fireEvent.change(within(form).getByLabelText('Parcelas'), { target: { value: '10' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(await screen.findByText('Despesa cadastrada.')).toBeTruthy()
    expect(gateway.createExpense).toHaveBeenCalledWith({
      description: 'Geladeira',
      amountCents: 250000,
      categoryId: food.id,
      paymentMethod: 'CREDIT',
      date: new Date(2026, 11, 10),
      installmentCount: 10,
      amountType: 'TOTAL',
      recurring: false,
      note: '',
    })
    expect(screen.queryByRole('form', { name: 'Nova despesa' })).toBeNull()
    await waitFor(() => expect(gateway.listExpenses).toHaveBeenCalledTimes(2))
    expect(gateway.monthlySummary).toHaveBeenCalledTimes(2)
  })

  it('pergunta se o valor é da parcela e aceita compra já em andamento', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    expect(within(form).queryByLabelText('Parcela atual')).toBeNull()

    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Sofá' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')
    fireEvent.change(within(form).getByLabelText('Data da compra'), { target: { value: '2026-12-10' } })
    fireEvent.change(within(form).getByLabelText('Parcelas'), { target: { value: '10' } })
    await chooseOption(within(form).getByLabelText('O valor informado é'), 'INSTALLMENT')
    fireEvent.change(within(form).getByLabelText('Parcela atual'), { target: { value: '8' } })
    fireEvent.change(within(form).getByLabelText('Valor da parcela'), { target: { value: '100000' } })
    expect(within(form).getByLabelText('Data da parcela atual')).toBeTruthy()
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    await waitFor(() => expect(gateway.createExpense).toHaveBeenCalledTimes(1))
    expect(gateway.createExpense).toHaveBeenCalledWith(
      expect.objectContaining({
        amountCents: 100000,
        installmentCount: 10,
        firstInstallmentNumber: 8,
        amountType: 'INSTALLMENT',
      }),
    )
  })

  it('mostra o cartão abaixo da forma de pagamento só quando a despesa tem um', async () => {
    renderPage(
      fakeExpensesGateway({
        listExpenses: vi.fn(async () => [
          monthly(expense({ id: 'e-card', description: 'Petlove Saúde', paymentMethod: 'CREDIT', card: nubank })),
          monthly(expense({ id: 'e-pix', description: 'Padaria' })),
        ]),
      }),
    )
    const grid = await table()

    const withCard = within(grid).getByRole('cell', { name: 'Petlove Saúde' }).closest('tr')
    const withoutCard = within(grid).getByRole('cell', { name: 'Padaria' }).closest('tr')
    expect(withCard && within(withCard).getByText(`${nubank.name} •••• ${nubank.lastDigits}`)).toBeTruthy()
    expect(withoutCard && within(withoutCard).queryByText(/••••/)).toBeNull()
  })

  it('recusa parcela atual maior que o número de parcelas', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    fireEvent.change(within(form).getByLabelText('Parcelas'), { target: { value: '3' } })
    fireEvent.change(within(form).getByLabelText('Parcela atual'), { target: { value: '4' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))
    expect(await within(form).findByText('Use um número de 1 a 3.')).toBeTruthy()
    expect(gateway.createExpense).not.toHaveBeenCalled()
  })

  it('oferece o cartão só no crédito e envia o cartão escolhido', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })

    expect(within(form).queryByLabelText('Cartão')).toBeNull()
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'CREDIT')
    await chooseOption(await within(form).findByLabelText('Cartão'), nubank.id)
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Notebook' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '300000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    await waitFor(() => expect(gateway.createExpense).toHaveBeenCalled())
    expect(gateway.createExpense).toHaveBeenCalledWith(expect.objectContaining({ paymentMethod: 'CREDIT', cardId: nubank.id }))
  })

  it('não envia o cartão quando a forma de pagamento deixa de ser crédito', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'CREDIT')
    await chooseOption(await within(form).findByLabelText('Cartão'), nubank.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Mercado' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '5000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    await waitFor(() => expect(gateway.createExpense).toHaveBeenCalled())
    expect(vi.mocked(gateway.createExpense).mock.calls[0][0].cardId).toBeUndefined()
  })

  it('mostra o atalho para cadastrar cartão no crédito quando não há nenhum', async () => {
    renderPage(fakeExpensesGateway({ listCards: vi.fn(async () => []) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'CREDIT')

    expect(await within(form).findByText(/Você ainda não tem cartão cadastrado/)).toBeTruthy()
    expect(within(form).getByRole('link', { name: 'Cadastrar cartão' }).getAttribute('href')).toBe('/cartoes')
  })

  it('avisa quando os cartões não carregam', async () => {
    renderPage(fakeExpensesGateway({ listCards: vi.fn().mockRejectedValue(new Error('falha')) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'CREDIT')

    expect(await within(form).findByText(/Não foi possível carregar seus cartões/)).toBeTruthy()
  })

  it('mostra nos campos os erros de validação da API', async () => {
    const createExpense = vi.fn().mockRejectedValue(
      new ApiError({
        kind: 'validation',
        message: 'Dados inválidos.',
        fieldErrors: { description: ['Descrição muito longa.'] },
        formErrors: [],
      }),
    )
    renderPage(fakeExpensesGateway({ createExpense }))
    await table()
    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })

    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Mercado' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '1000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(await within(form).findByText('Descrição muito longa.')).toBeTruthy()
    expect(within(form).getByLabelText('Descrição').getAttribute('aria-invalid')).toBe('true')
  })

  it('edita uma despesa com parcelas pagas sem mexer em valor, data e parcelas', async () => {
    const gateway = renderPage()
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Editar Televisão' }))
    const form = await screen.findByRole('form', { name: 'Editar despesa' })
    expect(document.activeElement).toBe(within(form).getByRole('heading', { name: 'Editar despesa' }))

    expect(within(form).getByLabelText('Valor total')).toHaveProperty('disabled', true)
    expect(within(form).getByLabelText('Data da compra')).toHaveProperty('disabled', true)
    expect(within(form).getByLabelText('Parcelas')).toHaveProperty('disabled', true)

    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'TV da sala' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(await screen.findByText('Despesa atualizada.')).toBeTruthy()
    await waitFor(() => expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Editar Televisão' })))
    expect(gateway.updateExpense).toHaveBeenCalledWith(tvInstallments.id, {
      description: 'TV da sala',
      amountCents: 300000,
      categoryId: tvInstallments.category.id,
      paymentMethod: 'CREDIT',
      date: new Date(2026, 9, 20),
      installmentCount: 3,
      amountType: 'TOTAL',
      recurring: false,
      note: '',
    })
  })

  it('pergunta se a edição de uma despesa fixa vale só para esta ou também para as seguintes', async () => {
    const aluguel = expense({ id: 'e-fixa', description: 'Aluguel', recurring: true })
    const gateway = renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => [monthly(aluguel)]) }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Editar Aluguel' }))
    const form = await screen.findByRole('form', { name: 'Editar despesa' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Aluguel novo' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    const dialog = await screen.findByRole('alertdialog', { name: 'Editar despesa fixa' })
    expect(gateway.updateExpense).not.toHaveBeenCalled()

    fireEvent.click(within(dialog).getByRole('button', { name: 'Cancelar' }))
    expect(screen.getByLabelText('Descrição')).toHaveProperty('value', 'Aluguel novo')

    fireEvent.click(screen.getByRole('button', { name: 'Salvar despesa' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Esta e as seguintes' }))

    expect(await screen.findByText('Despesa atualizada.')).toBeTruthy()
    expect(gateway.updateExpense).toHaveBeenCalledWith(
      'e-fixa',
      expect.objectContaining({ description: 'Aluguel novo', recurring: true, recurringScope: 'THIS_AND_FOLLOWING' }),
    )
  })

  it('mostra o campo Repetir até só com a despesa fixa e envia o mês escolhido', async () => {
    const aluguel = expense({ id: 'e-fixa', description: 'Aluguel', recurring: true, recurringUntil: '2027-12' })
    const gateway = renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => [monthly(aluguel)]) }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Editar Aluguel' }))
    const form = await screen.findByRole('form', { name: 'Editar despesa' })
    expect(within(form).getByLabelText('Repetir até (opcional)')).toHaveProperty('value', '2027-12')

    fireEvent.change(within(form).getByLabelText('Repetir até (opcional)'), { target: { value: '2028-03' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Esta e as seguintes' }))

    expect(await screen.findByText('Despesa atualizada.')).toBeTruthy()
    expect(gateway.updateExpense).toHaveBeenCalledWith('e-fixa', expect.objectContaining({ recurringUntil: '2028-03' }))
  })

  it('limpar o campo Repetir até remove o limite', async () => {
    const aluguel = expense({ id: 'e-fixa', description: 'Aluguel', recurring: true, recurringUntil: '2027-12' })
    const gateway = renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => [monthly(aluguel)]) }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Editar Aluguel' }))
    const form = await screen.findByRole('form', { name: 'Editar despesa' })
    fireEvent.click(within(form).getByRole('button', { name: 'Limpar' }))
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Esta e as seguintes' }))

    expect(await screen.findByText('Despesa atualizada.')).toBeTruthy()
    expect(gateway.updateExpense).toHaveBeenCalledWith('e-fixa', expect.objectContaining({ recurringUntil: undefined }))
  })

  it('manda só esta quando a pessoa escolhe esse caminho', async () => {
    const aluguel = expense({ id: 'e-fixa', description: 'Aluguel', recurring: true })
    const gateway = renderPage(fakeExpensesGateway({ listExpenses: vi.fn(async () => [monthly(aluguel)]) }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Editar Aluguel' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Salvar despesa' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Só esta' }))

    await waitFor(() =>
      expect(gateway.updateExpense).toHaveBeenCalledWith('e-fixa', expect.objectContaining({ recurringScope: 'THIS' })),
    )
  })

  it('cadastra uma despesa fixa pelo formulário e recusa fixa parcelada', async () => {
    const gateway = renderPage()
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })
    fireEvent.change(within(form).getByLabelText('Descrição'), { target: { value: 'Aluguel' } })
    fireEvent.change(within(form).getByLabelText('Valor total'), { target: { value: '150000' } })
    await chooseOption(within(form).getByLabelText('Categoria'), food.id)
    await chooseOption(within(form).getByLabelText('Forma de pagamento'), 'PIX')
    fireEvent.change(within(form).getByLabelText('Data da compra'), { target: { value: '2026-12-05' } })
    fireEvent.click(within(form).getByRole('switch', { name: /Despesa fixa/ }))
    fireEvent.change(within(form).getByLabelText('Parcelas'), { target: { value: '3' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(within(form).getByText('Despesa fixa é à vista: use 1 parcela.')).toBeTruthy()
    expect(gateway.createExpense).not.toHaveBeenCalled()

    fireEvent.change(within(form).getByLabelText('Parcelas'), { target: { value: '1' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar despesa' }))

    expect(await screen.findByText('Despesa cadastrada.')).toBeTruthy()
    expect(gateway.createExpense).toHaveBeenCalledWith(expect.objectContaining({ description: 'Aluguel', recurring: true }))
  })

  it('pede confirmação antes de excluir', async () => {
    const gateway = renderPage()
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Excluir Mercado' }))
    const dialog = screen.getByRole('alertdialog', { name: 'Excluir Mercado?' })
    expect(document.activeElement).toBe(within(dialog).getByRole('button', { name: 'Cancelar' }))

    fireEvent.keyDown(dialog, { key: 'Escape' })
    expect(screen.queryByRole('alertdialog')).toBeNull()
    expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Excluir Mercado' }))
    expect(gateway.deleteExpense).not.toHaveBeenCalled()

    fireEvent.click(screen.getByRole('button', { name: 'Excluir Mercado' }))
    fireEvent.click(screen.getByRole('button', { name: 'Excluir despesa' }))

    expect(await screen.findByText('Despesa excluída.')).toBeTruthy()
    expect(gateway.deleteExpense).toHaveBeenCalledWith('e-1')
    await waitFor(() => expect(document.activeElement).toBe(screen.getByRole('heading', { level: 1, name: 'Planilha' })))
  })

  it('mostra o motivo quando a API recusa a exclusão', async () => {
    const deleteExpense = vi.fn().mockRejectedValue(
      new ApiError({
        kind: 'request',
        message: 'Despesa com parcelas pagas não pode ser excluída.',
        code: 'EXPENSE_HAS_PAID_INSTALLMENTS',
      }),
    )
    renderPage(fakeExpensesGateway({ deleteExpense }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Excluir Televisão' }))
    fireEvent.click(screen.getByRole('button', { name: 'Excluir despesa' }))

    expect(await screen.findByText('Despesa com parcelas pagas não pode ser excluída.')).toBeTruthy()
    await waitFor(() => expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Excluir Televisão' })))
  })

  it('marca a parcela do mês como paga e recarrega os totais', async () => {
    const monthlySummary = vi.fn().mockResolvedValueOnce(summary()).mockResolvedValue(summary({ paidCents: 46906 }))
    const gateway = renderPage(fakeExpensesGateway({ monthlySummary }))
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Pendente. Marcar Mercado como paga' }))

    expect(await screen.findByText('Parcela de Mercado marcada como paga.')).toBeTruthy()
    expect(gateway.payInstallment).toHaveBeenCalledWith('e-1', 1)
    expect(await screen.findByText('R$ 469,06')).toBeTruthy()
  })
})

const coupleAccount = { id: 'acc-1', name: 'Casa', members: [] } as unknown as NonNullable<ProfileState['account']>

function renderWithProfile(gateway: ReturnType<typeof fakeExpensesGateway>, state: Partial<ProfileState>) {
  const router = createMemoryRouter([{ path: '/planilha', element: <ExpensesPage /> }], {
    initialEntries: ['/planilha?mes=2026-12'],
  })
  const profile: ProfileState = {
    profile: 'PERSONAL',
    selected: 'PERSONAL',
    account: coupleAccount,
    loaded: true,
    select: vi.fn(),
    reload: vi.fn(async () => undefined),
    ...state,
  }
  render(
    <AuthProvider session={signedInSession()}>
      <ProfileContext value={profile}>
        <ExpensesGatewayContext value={gateway}>
          <RouterProvider router={router} />
        </ExpensesGatewayContext>
      </ProfileContext>
    </AuthProvider>,
  )
}

describe('edição em lote', () => {
  const second = expense({ id: 'e-3', description: 'Padaria',
    amountCents: 3280,
    installments: [{ number: 1, amountCents: 3280, dueDate: new Date(2026, 11, 5), paid: false }],
  })

  function lotGateway() {
    return fakeExpensesGateway({
      listExpenses: vi.fn(async () => [monthly(expense()), monthly(second), monthly(tvInstallments, 3)]),
    })
  }

  async function select(...names: string[]) {
    await table()
    for (const name of names) fireEvent.click(screen.getByRole('checkbox', { name: `Selecionar ${name}` }))
  }

  it('mostra a barra com a contagem só com despesas marcadas', async () => {
    renderPage(lotGateway())
    await table()
    expect(screen.queryByRole('region', { name: 'Ações em lote' })).toBeNull()

    await select('Mercado', 'Padaria')

    const bar = screen.getByRole('region', { name: 'Ações em lote' })
    expect(within(bar).getByText(/2 selecionadas/)).toBeTruthy()
    fireEvent.click(within(bar).getByRole('button', { name: 'Limpar' }))
    expect(screen.queryByRole('region', { name: 'Ações em lote' })).toBeNull()
  })

  it('a seleção só vale para as despesas que continuam listadas', async () => {
    renderPage(lotGateway())
    await select('Mercado', 'Padaria')
    fireEvent.change(screen.getByRole('searchbox', { name: 'Buscar' }), { target: { value: 'Padaria' } })

    const bar = screen.getByRole('region', { name: 'Ações em lote' })
    expect(within(bar).getByText('1 selecionada')).toBeTruthy()
  })

  it('seleciona todas as listadas pelo cabeçalho', async () => {
    renderPage(lotGateway())
    await table()
    fireEvent.click(screen.getByRole('checkbox', { name: 'Selecionar todas as despesas listadas' }))
    expect(within(screen.getByRole('region', { name: 'Ações em lote' })).getByText(/3 selecionadas/)).toBeTruthy()
  })

  it('troca a categoria mantendo valor, data e parcelas, inclusive com parcela paga', async () => {
    const gateway = renderPage(lotGateway())
    await select('Mercado', 'Televisão')

    fireEvent.click(screen.getByRole('button', { name: 'Trocar categoria' }))
    const dialog = await screen.findByRole('dialog')
    await chooseOption(within(dialog).getByRole("combobox", { name: "Nova categoria" }), "c-transport")
    fireEvent.click(within(dialog).getByRole('button', { name: 'Aplicar' }))

    await waitFor(() => expect(gateway.updateExpense).toHaveBeenCalledTimes(1))
    expect(gateway.updateExpense).toHaveBeenCalledWith(
      'e-1',
      expect.objectContaining({ categoryId: 'c-transport', amountCents: 23450, installmentCount: 1 }),
    )
    expect(await screen.findByText(/1 com categoria trocada; 1 já estavam/)).toBeTruthy()
  })

  it('marca as selecionadas como pagas e pula as que já estão', async () => {
    const gateway = renderPage(lotGateway())
    await select('Mercado', 'Padaria')

    fireEvent.click(screen.getByRole('button', { name: 'Marcar como paga' }))

    await waitFor(() => expect(gateway.payInstallment).toHaveBeenCalledTimes(2))
    expect(gateway.payInstallment).toHaveBeenCalledWith('e-1', 1)
    expect(gateway.payInstallment).toHaveBeenCalledWith('e-3', 1)
    expect(await screen.findByText('2 marcadas como pagas.')).toBeTruthy()
  })

  it('exclui com confirmação e não apaga despesa com parcela paga', async () => {
    const gateway = renderPage(lotGateway())
    await select('Mercado', 'Televisão')

    fireEvent.click(screen.getByRole('button', { name: 'Excluir' }))
    const dialog = await screen.findByRole('dialog')
    expect(within(dialog).getByText(/1 despesa tem parcela paga/)).toBeTruthy()
    expect(gateway.deleteExpense).not.toHaveBeenCalled()
    fireEvent.click(within(dialog).getByRole('button', { name: 'Excluir' }))

    await waitFor(() => expect(gateway.deleteExpense).toHaveBeenCalledTimes(1))
    expect(gateway.deleteExpense).toHaveBeenCalledWith('e-1')
  })

  it('lista as que falharam sem desfazer as outras', async () => {
    const gateway = renderPage(
      fakeExpensesGateway({
        listExpenses: vi.fn(async () => [monthly(expense()), monthly(second)]),
        payInstallment: vi
          .fn<ExpensesGateway['payInstallment']>()
          .mockRejectedValueOnce(new Error('falhou'))
          .mockResolvedValue(expense()),
      }),
    )
    await select('Mercado', 'Padaria')

    fireEvent.click(screen.getByRole('button', { name: 'Marcar como paga' }))

    await waitFor(() => expect(gateway.payInstallment).toHaveBeenCalledTimes(2))
    expect(await screen.findByText(/Algumas despesas não foram alteradas: Mercado/)).toBeTruthy()
  })
})

describe('perfil da despesa', () => {
  it('move a despesa para o outro perfil e recarrega a planilha', async () => {
    const gateway = fakeExpensesGateway()
    renderWithProfile(gateway, {})
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Mover Mercado para o Casal' }))
    fireEvent.click(screen.getByRole('button', { name: 'Mover despesa' }))

    expect(await screen.findByText('Mercado movida para o perfil Casal.')).toBeTruthy()
    expect(gateway.moveExpense).toHaveBeenCalledWith('e-1', 'COUPLE')
  })

  it('no perfil do casal o destino é o pessoal', async () => {
    const gateway = fakeExpensesGateway()
    renderWithProfile(gateway, { profile: 'COUPLE', selected: 'COUPLE' })
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Mover Mercado para o Pessoal' }))
    fireEvent.click(screen.getByRole('button', { name: 'Mover despesa' }))

    await waitFor(() => expect(gateway.moveExpense).toHaveBeenCalledWith('e-1', 'PERSONAL'))
  })

  it('mostra o motivo quando a API recusa a mudança de perfil', async () => {
    const moveExpense = vi.fn().mockRejectedValue(
      new ApiError({ kind: 'request', message: 'Despesa fixa não pode ser movida de perfil.', code: 'CONFLICT' }),
    )
    renderWithProfile(fakeExpensesGateway({ moveExpense }), {})
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Mover Mercado para o Casal' }))
    fireEvent.click(screen.getByRole('button', { name: 'Mover despesa' }))

    expect(await screen.findByText('Despesa fixa não pode ser movida de perfil.')).toBeTruthy()
  })

  it('sem conta compartilhada não oferece mover nem mostra o perfil no formulário', async () => {
    renderWithProfile(fakeExpensesGateway(), { account: null })
    await table()

    expect(screen.queryByRole('button', { name: /Mover Mercado/ })).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    await screen.findByRole('form', { name: 'Nova despesa' })
    expect(screen.queryByText(/Será salva no perfil/)).toBeNull()
  })

  it('o formulário avisa em que perfil a despesa será salva', async () => {
    renderWithProfile(fakeExpensesGateway(), {})
    await table()

    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa' }))
    const form = await screen.findByRole('form', { name: 'Nova despesa' })

    expect(within(form).getByText(/Será salva no perfil/).textContent).toContain('Pessoal')
  })
})

describe('ExpensesPage exportação', () => {
  it('abre o modal de exportação com a prévia e baixa o CSV do mês inteiro', async () => {
    const gateway = renderPage()
    const created = vi.fn(() => 'blob:csv')
    URL.createObjectURL = created
    URL.revokeObjectURL = vi.fn()
    const click = vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(() => {})

    fireEvent.click(await screen.findByRole('button', { name: 'Exportar' }))
    const dialog = await screen.findByRole('dialog', { name: 'Exportar o mês' })
    expect(await within(dialog).findByRole('table', { name: 'Prévia das primeiras linhas do arquivo' })).toBeTruthy()
    expect(gateway.listExpenses).toHaveBeenLastCalledWith('2026-12', {})

    fireEvent.click(within(dialog).getByRole('button', { name: 'Baixar CSV' }))
    expect(created).toHaveBeenCalledOnce()
    expect(click).toHaveBeenCalledOnce()
    click.mockRestore()
  })
})
