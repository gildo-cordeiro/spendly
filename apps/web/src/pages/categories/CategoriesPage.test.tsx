import type { Category } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, food, transport } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { CategoriesPage } from './CategoriesPage'
import { chooseOption } from '../../test/select'

const leisure: Category = {
  id: 'c-leisure',
  kind: 'EXPENSE',
  name: 'Lazer',
  icon: 'movie',
  color: '#D46BA3',
  budgetGroup: 'WANTS',
  archived: false,
}

const gifts: Category = { ...leisure, id: 'c-gifts', name: 'Presentes', icon: 'card_giftcard', archived: true }

const salary: Category = {
  ...leisure,
  id: 'c-salary',
  kind: 'INCOME',
  name: 'Salário',
  icon: 'payments',
  budgetGroup: 'UNCLASSIFIED',
}

const allCategories = [food, transport, leisure, gifts]

function categoryGateway(overrides: Parameters<typeof fakeExpensesGateway>[0] = {}) {
  return fakeExpensesGateway({
    listCategories: vi.fn(async (_includeArchived?: boolean, kind?: string) =>
      kind === 'INCOME' ? [salary] : allCategories,
    ),
    categorySpending: vi.fn(async () => [{ category: food, totalCents: 23450 }]),
    ...overrides,
  })
}

function renderPage(gateway = categoryGateway()) {
  const router = createMemoryRouter([{ path: '/categorias', element: <CategoriesPage /> }], {
    initialEntries: ['/categorias?mes=2026-12'],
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

function inUse() {
  return new ApiError({ kind: 'request', message: 'Categoria em uso.', code: 'CATEGORY_IN_USE' })
}

function section(name: string) {
  return screen.getByRole('region', { name })
}

describe('categorias', () => {
  it('receita em uso só oferece arquivar', async () => {
    const deleteCategory = vi.fn().mockRejectedValueOnce(inUse())
    renderPage(categoryGateway({ deleteCategory }))
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Salário' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir categoria' }))

    expect(await screen.findByText(/tem receitas/)).toBeTruthy()
    expect(screen.getByRole('button', { name: 'Arquivar' })).toBeTruthy()
    expect(screen.queryByRole('button', { name: 'Mover e excluir' })).toBeNull()
  })

  it('edita receita sem grupo 50/30/20', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Editar Salário' }))
    const form = await screen.findByRole('form', { name: 'Editar categoria' })
    expect(within(form).queryByRole('radio', { name: 'Receita' })).toBeNull()
    fireEvent.change(within(form).getByLabelText('Nome'), { target: { value: 'Salário CLT' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))

    await waitFor(() => expect(gateway.updateCategory).toHaveBeenCalled())
    const [, request] = vi.mocked(gateway.updateCategory).mock.calls[0]
    expect(request.kind).toBe('INCOME')
    expect(request.budgetGroup).toBeUndefined()
  })

  it('lista as categorias de receita e cria uma sem grupo 50/30/20', async () => {
    const gateway = renderPage()
    expect(await screen.findByText('Salário')).toBeTruthy()
    expect(gateway.listCategories).toHaveBeenCalledWith(true, 'INCOME')

    fireEvent.click(screen.getByRole('button', { name: 'Nova categoria' }))
    const form = await screen.findByRole('form', { name: 'Nova categoria' })
    fireEvent.click(within(form).getByRole('radio', { name: 'Receita' }))
    expect(within(form).queryByRole('radio', { name: 'Necessidades' })).toBeNull()
    fireEvent.change(within(form).getByLabelText('Nome'), { target: { value: 'Freela' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))

    await waitFor(() => expect(gateway.createCategory).toHaveBeenCalled())
    const request = vi.mocked(gateway.createCategory).mock.calls[0][0]
    expect(request.kind).toBe('INCOME')
    expect(request.budgetGroup).toBeUndefined()
  })

  it('agrupa as ativas no 50/30/20 com o gasto do mês vindo da API e separa as arquivadas', async () => {
    const gateway = renderPage()
    expect(await screen.findByText('R$ 234,50 no mês')).toBeTruthy()
    expect(gateway.listCategories).toHaveBeenCalledWith(true)
    expect(gateway.categorySpending).toHaveBeenCalledWith('2026-12')

    const needs = section('Necessidades')
    expect(within(needs).getByText('Alimentação')).toBeTruthy()
    expect(within(needs).getByText('Sem gastos no mês')).toBeTruthy()
    expect(within(section('Desejos')).getByText('Lazer')).toBeTruthy()
    expect(within(section('Poupança e investimentos')).getByText('Nenhuma categoria neste grupo.')).toBeTruthy()

    expect(screen.getByText('Arquivadas (1)')).toBeTruthy()
    expect(screen.getByRole('button', { name: 'Reativar Presentes' })).toBeTruthy()
  })

  it('mostra o uso do limite na linha e no quadro de limites do mês', async () => {
    renderPage(
      categoryGateway({
        categorySpending: vi.fn(async () => [
          {
            category: { ...leisure, monthlyLimitCents: 30000 },
            totalCents: 34000,
            limit: { limitCents: 30000, usedBasisPoints: 11333, remainingCents: -4000, status: 'EXCEEDED' as const },
          },
          {
            category: { ...food, monthlyLimitCents: 100000 },
            totalCents: 82000,
            limit: { limitCents: 100000, usedBasisPoints: 8200, remainingCents: 18000, status: 'NEAR_LIMIT' as const },
          },
        ]),
      }),
    )

    const overview = await screen.findByRole('region', { name: 'Limites do mês' })
    expect(within(overview).getByText('2 categorias perto do limite ou acima dele.')).toBeTruthy()
    expect(within(overview).getByText('R$ 40,00 acima')).toBeTruthy()
    expect(within(overview).getByText('R$ 180,00')).toBeTruthy()
    expect(within(section('Desejos')).getByText('Estourou o limite de R$ 300,00')).toBeTruthy()
    expect(within(section('Necessidades')).getByText('82% de R$ 1.000,00')).toBeTruthy()
    expect(screen.getAllByRole('progressbar', { name: /Uso do limite de/ }).length).toBeGreaterThanOrEqual(2)
  })

  it('apagar o limite ao editar envia 0 para removê-lo', async () => {
    const withLimit = { ...leisure, monthlyLimitCents: 30000 }
    const gateway = renderPage(
      categoryGateway({
        listCategories: vi.fn(async (_includeArchived?: boolean, kind?: string) =>
          kind === 'INCOME' ? [salary] : [food, withLimit],
        ),
      }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Editar Lazer' }))
    const form = await screen.findByRole('form', { name: 'Editar categoria' })
    fireEvent.change(within(form).getByLabelText('Limite mensal (opcional)'), { target: { value: '' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))

    await waitFor(() => expect(gateway.updateCategory).toHaveBeenCalled())
    expect(vi.mocked(gateway.updateCategory).mock.calls[0][1].monthlyLimitCents).toBe(0)
  })

  it('envia o limite mensal digitado ao criar a categoria', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova categoria' }))
    const form = await screen.findByRole('form', { name: 'Nova categoria' })
    fireEvent.change(within(form).getByLabelText('Nome'), { target: { value: 'Pets' } })
    fireEvent.change(within(form).getByLabelText('Limite mensal (opcional)'), { target: { value: '50000' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))

    await waitFor(() => expect(gateway.createCategory).toHaveBeenCalled())
    expect(vi.mocked(gateway.createCategory).mock.calls[0][0].monthlyLimitCents).toBe(50000)
  })

  it('diz que o gasto está indisponível quando ele falha, sem confundir com sem gastos', async () => {
    renderPage(
      categoryGateway({
        categorySpending: vi.fn(async () => Promise.reject(new ApiError({ kind: 'server', message: 'Erro no servidor.' }))),
      }),
    )
    expect(await screen.findByText('Erro no servidor.')).toBeTruthy()
    expect(within(section('Necessidades')).getAllByText('Gasto indisponível')).toHaveLength(2)
    expect(screen.queryByText(/Sem gastos/)).toBeNull()
  })

  it('mostra erro com nova tentativa quando a lista falha', async () => {
    let failed = false
    const listCategories = vi.fn(async (_includeArchived?: boolean, kind?: string) => {
      if (!failed) {
        failed = true
        throw new ApiError({ kind: 'network', message: 'Sem conexão.' })
      }
      return kind === 'INCOME' ? [salary] : allCategories
    })
    renderPage(categoryGateway({ listCategories }))
    fireEvent.click(await screen.findByRole('button', { name: 'Tentar de novo' }))
    expect(await screen.findByText('Lazer')).toBeTruthy()
  })

  it('cria uma categoria com nome, grupo, cor e ícone', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Nova categoria' }))
    const form = screen.getByRole('form', { name: 'Nova categoria' })

    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))
    expect(within(form).getByText('Informe o nome.')).toBeTruthy()
    expect(gateway.createCategory).not.toHaveBeenCalled()

    fireEvent.change(within(form).getByLabelText('Nome'), { target: { value: '  Viagens ' } })
    fireEvent.click(within(form).getByRole('radio', { name: 'Desejos' }))
    fireEvent.click(within(form).getByRole('radio', { name: 'Turquesa' }))
    fireEvent.click(within(form).getByRole('radio', { name: 'Avião' }))
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))

    await waitFor(() =>
      expect(gateway.createCategory).toHaveBeenCalledWith({
        name: 'Viagens',
        kind: 'EXPENSE',
        budgetGroup: 'WANTS',
        color: '#1FA2A6',
        icon: 'flight',
      }),
    )
    expect(await screen.findByText('Categoria Viagens criada.')).toBeTruthy()
    expect(screen.queryByRole('form')).toBeNull()
    expect(gateway.listCategories).toHaveBeenCalledTimes(4)
  })

  it('edita uma categoria e mostra nome repetido no campo', async () => {
    const updateCategory = vi
      .fn()
      .mockRejectedValueOnce(
        new ApiError({ kind: 'request', message: 'Já existe uma categoria com esse nome.', code: 'CATEGORY_NAME_TAKEN' }),
      )
      .mockResolvedValue(leisure)
    const gateway = renderPage(categoryGateway({ updateCategory }))
    fireEvent.click(await screen.findByRole('button', { name: 'Editar Lazer' }))
    const form = screen.getByRole('form', { name: 'Editar categoria' })
    const name = within(form).getByLabelText('Nome')
    expect(name).toHaveProperty('value', 'Lazer')
    expect(within(form).getByRole('radio', { name: 'Rosa' })).toHaveProperty('checked', true)
    expect(within(form).getByRole('radio', { name: 'Cinema' })).toHaveProperty('checked', true)

    fireEvent.change(name, { target: { value: 'Alimentação' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))
    expect(await within(form).findByText('Já existe uma categoria com esse nome.')).toBeTruthy()

    fireEvent.change(name, { target: { value: 'Passeios' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Salvar categoria' }))
    await waitFor(() =>
      expect(gateway.updateCategory).toHaveBeenLastCalledWith('c-leisure', {
        name: 'Passeios',
        kind: 'EXPENSE',
        budgetGroup: 'WANTS',
        color: '#D46BA3',
        icon: 'movie',
      }),
    )
    expect(await screen.findByText('Categoria Passeios atualizada.')).toBeTruthy()
  })

  it('arquiva e reativa', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Arquivar Lazer' }))
    await waitFor(() => expect(gateway.archiveCategory).toHaveBeenCalledWith('c-leisure'))
    expect(await screen.findByText(/Categoria Lazer arquivada/)).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: 'Reativar Presentes' }))
    await waitFor(() => expect(gateway.unarchiveCategory).toHaveBeenCalledWith('c-gifts'))
    expect(await screen.findByText('Categoria Presentes reativada.')).toBeTruthy()
  })

  it('fecha a edição da categoria arquivada e mantém o foco no botão quando arquivar falha', async () => {
    const archiveCategory = vi
      .fn()
      .mockRejectedValueOnce(new ApiError({ kind: 'network', message: 'Sem conexão.' }))
      .mockResolvedValue({ ...leisure, archived: true })
    renderPage(categoryGateway({ archiveCategory }))
    fireEvent.click(await screen.findByRole('button', { name: 'Editar Lazer' }))
    const archive = screen.getByRole('button', { name: 'Arquivar Lazer', hidden: true })
    fireEvent.click(archive)
    expect(await screen.findByText('Sem conexão.')).toBeTruthy()
    await waitFor(() => expect(document.activeElement).toBe(archive))
    expect(screen.getByRole('form', { name: 'Editar categoria' })).toBeTruthy()

    fireEvent.click(archive)
    expect(await screen.findByText(/Categoria Lazer arquivada/)).toBeTruthy()
    expect(screen.queryByRole('form')).toBeNull()
  })

  it('exclui uma categoria sem despesas depois de confirmar', async () => {
    const gateway = renderPage()
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Lazer' }))
    const dialog = screen.getByRole('alertdialog', { name: 'Excluir Lazer?' })
    fireEvent.click(within(dialog).getByRole('button', { name: 'Excluir categoria' }))
    await waitFor(() => expect(gateway.deleteCategory).toHaveBeenCalledWith('c-leisure', undefined))
    expect(await screen.findByText('Categoria Lazer excluída.')).toBeTruthy()
    expect(screen.queryByRole('alertdialog')).toBeNull()
  })

  it('com despesas, oferece mover para outra categoria ativa e excluir', async () => {
    const deleteCategory = vi.fn().mockRejectedValueOnce(inUse()).mockResolvedValue(undefined)
    const gateway = renderPage(categoryGateway({ deleteCategory }))
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Alimentação' }))
    fireEvent.click(screen.getByRole('button', { name: 'Excluir categoria' }))

    const dialog = await screen.findByRole('alertdialog', { name: 'Excluir Alimentação?' })
    await within(dialog).findByText(/Esta categoria tem despesas/)
    const destination = within(dialog).getByLabelText('Mover despesas para')
    fireEvent.keyDown(destination, { key: 'Enter' })
    const options = (await screen.findAllByRole('option')).map((option) => option.textContent)
    await chooseOption(destination, '')
    expect(options).toEqual(['Selecione', 'Lazer', 'Transporte'])

    fireEvent.click(within(dialog).getByRole('button', { name: 'Mover e excluir' }))
    expect(within(dialog).getByText('Escolha para onde vão as despesas.')).toBeTruthy()

    await chooseOption(destination, 'c-transport')
    fireEvent.click(within(dialog).getByRole('button', { name: 'Mover e excluir' }))
    await waitFor(() => expect(gateway.deleteCategory).toHaveBeenLastCalledWith('c-food', 'c-transport'))
    expect(await screen.findByText('Despesas movidas para Transporte e categoria Alimentação excluída.')).toBeTruthy()
  })

  it('com despesas, permite arquivar em vez de excluir', async () => {
    const gateway = renderPage(categoryGateway({ deleteCategory: vi.fn().mockRejectedValue(inUse()) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Alimentação' }))
    fireEvent.click(screen.getByRole('button', { name: 'Excluir categoria' }))
    const dialog = await screen.findByRole('alertdialog')
    fireEvent.click(await within(dialog).findByRole('button', { name: 'Arquivar' }))
    await waitFor(() => expect(gateway.archiveCategory).toHaveBeenCalledWith('c-food'))
    expect(await screen.findByText(/Categoria Alimentação arquivada/)).toBeTruthy()
  })

  it('arquivada com despesas só pode mover, não arquivar de novo', async () => {
    renderPage(categoryGateway({ deleteCategory: vi.fn().mockRejectedValue(inUse()) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Excluir Presentes' }))
    fireEvent.click(screen.getByRole('button', { name: 'Excluir categoria' }))
    const dialog = await screen.findByRole('alertdialog')
    await within(dialog).findByRole('button', { name: 'Mover e excluir' })
    expect(within(dialog).queryByRole('button', { name: 'Arquivar' })).toBeNull()
  })
})
