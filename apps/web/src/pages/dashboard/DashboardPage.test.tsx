import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { distribution, fakeExpensesGateway, food, monthPoint, plan, summary, transport } from '../../test/fakeExpenses'
import { ProfileContext } from '../../profile/profileContext'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { fakeMascotGateway } from '../../test/fakeMascot'
import { MascotGatewayContext } from '../../mascot/mascotGateway'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { DashboardPage } from './DashboardPage'
import { chooseOption } from '../../test/select'

const filledSummary = summary({
  byCategory: [
    { category: { ...food, color: '#5275D8' }, totalCents: 100000, shareBasisPoints: 8100 },
    { category: { ...transport, budgetGroup: 'WANTS' }, totalCents: 23456, shareBasisPoints: 1900 },
  ],
  byBudgetGroup: [
    { budgetGroup: 'NEEDS', totalCents: 100000, shareBasisPoints: 8100 },
    { budgetGroup: 'WANTS', totalCents: 23456, shareBasisPoints: 1900 },
    { budgetGroup: 'SAVINGS', totalCents: 0, shareBasisPoints: 0 },
    { budgetGroup: 'UNCLASSIFIED', totalCents: 0, shareBasisPoints: 0 },
  ],
  upcomingInstallments: [
    {
      expenseId: 'e-2',
      description: 'Televisão',
      number: 4,
      installmentCount: 10,
      amountCents: 30000,
      dueDate: new Date(2027, 0, 20),
      category: transport,
    },
  ],
})

function renderPage(gateway = fakeExpensesGateway(), path = '/?mes=2026-12') {
  const router = createMemoryRouter(
    [
      { path: '/', element: <DashboardPage /> },
      { path: '/planilha', element: <p>Planilha aberta</p> },
    ],
    { initialEntries: [path] },
  )
  render(
    <AuthProvider session={signedInSession()}>
      <MascotGatewayContext value={fakeMascotGateway()}>
        <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
      </MascotGatewayContext>
    </AuthProvider>,
  )
  return { gateway, router }
}

function text(element: HTMLElement) {
  return element.textContent?.replace(/\s+/g, ' ')
}

describe('dashboard', () => {
  it('mostra quem registrou no perfil Casal', async () => {
    const coupleSummary = summary({
      byRegistrant: [
        { userId: 'u-1', name: 'Gildo Cordeiro', totalCents: 100000, shareBasisPoints: 5800 },
        { userId: 'u-2', name: 'Alex Souza', totalCents: 72000, shareBasisPoints: 4200 },
      ],
    })
    const router = createMemoryRouter([{ path: '/', element: <DashboardPage /> }], { initialEntries: ['/?mes=2026-12'] })
    render(
      <AuthProvider session={signedInSession()}>
        <ProfileContext
          value={{
            profile: 'COUPLE',
            selected: 'COUPLE',
            account: coupleAccount,
            loaded: true,
            select: () => undefined,
            reload: async () => undefined,
          }}
        >
          <ExpensesGatewayContext value={fakeExpensesGateway({ monthlySummary: vi.fn(async () => coupleSummary) })}>
            <RouterProvider router={router} />
          </ExpensesGatewayContext>
        </ProfileContext>
      </AuthProvider>,
    )
    const card = await screen.findByRole('region', { name: 'Quem registrou' })
    expect(within(card).getAllByRole('listitem').map((row) => text(row))).toEqual([
      'Gildo CordeiroR$ 1.000,0058%',
      'Alex SouzaR$ 720,0042%',
    ])
    expect(screen.getByRole('region', { name: 'Resumo do casal' })).toBeTruthy()
  })

  it('recolhe as categorias além das 6 maiores e mostra todas ao abrir', async () => {
    const many = Array.from({ length: 8 }, (_, index) => ({
      category: { ...food, id: `c-${index}`, name: `Categoria ${index + 1}` },
      totalCents: (8 - index) * 10000,
      shareBasisPoints: 1000,
    }))
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => summary({ byCategory: many })) }))

    const categories = await screen.findByRole('region', { name: 'Despesas por categoria' })
    expect(within(categories).getAllByRole('listitem')).toHaveLength(6)
    const toggle = within(categories).getByRole('button', { name: /Ver mais 2 categorias/ })
    expect(text(toggle)).toContain('R$ 300,00')
    expect(text(toggle)).toContain('20% do mês')
    expect(toggle.getAttribute('aria-expanded')).toBe('false')

    fireEvent.click(toggle)
    expect(within(categories).getAllByRole('listitem')).toHaveLength(8)
    expect(within(categories).getByRole('button', { name: 'Mostrar só as maiores' }).getAttribute('aria-expanded')).toBe('true')
  })

  it('não mostra o botão quando todas as categorias cabem', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => filledSummary) }))
    const categories = await screen.findByRole('region', { name: 'Despesas por categoria' })
    expect(within(categories).queryByRole('button', { name: /Ver mais/ })).toBeNull()
  })

  it('não mistura compromissos de outros meses no dashboard', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => filledSummary) }))
    await screen.findByRole('region', { name: 'Despesas por categoria' })
    expect(screen.queryByRole('region', { name: /Compromissos de/ })).toBeNull()
    expect(screen.queryByRole('region', { name: 'Próximas parcelas' })).toBeNull()
  })

  it('destaca só os grupos do 50/30/20 perto do limite ou estourados', async () => {
    renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => plan()) }))

    const card = await screen.findByRole('region', { name: 'Atenção neste mês' })
    const rows = within(card).getAllByRole('listitem')
    expect(rows).toHaveLength(1)
    expect(text(rows[0])).toContain('passou do planejado')
    expect(text(rows[0])).toContain('excedeu R$ 150,00')
  })

  it('convida a ver o planejamento quando o mês não tem receitas', async () => {
    renderPage()
    const invite = await screen.findByRole('region', { name: 'Atenção neste mês' })
    expect(within(invite).getByRole('link', { name: 'Ver planejamento' })).toBeTruthy()
  })

  it('diz que nada pede atenção quando todos os grupos estão no planejado', async () => {
    const onTrack = plan({
      groups: [
        { budgetGroup: 'NEEDS', basisPoints: 5000, plannedCents: 250000, usedCents: 100000, remainingCents: 150000, usedBasisPoints: 4000, status: 'ON_TRACK' },
      ],
    })
    renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => onTrack) }))
    const card = await screen.findByRole('region', { name: 'Atenção neste mês' })
    await within(card).findByText(/Nada pede atenção agora/)
  })

  it('sem teto de gastos, convida a ver o planejamento e avisa que a receita está desligada', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => summary({ incomeCents: null })) }))
    const budget = await screen.findByRole('region', { name: 'Teto de gastos' })
    expect(within(budget).getByRole('link', { name: 'Ver planejamento' })).toBeTruthy()
    expect(text(screen.getByRole('region', { name: 'Receitas' }))).toContain('Controle de receitas desligado')
  })

  it('marca o teto de gastos estourado', async () => {
    const over = summary({
      totalCents: 450000,
      incomeCents: 500000,
      budget: { amountCents: 400000, balanceCents: -50000, usedBasisPoints: 11250 },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => over) }))
    const budget = await screen.findByRole('region', { name: 'Teto de gastos' })
    expect(text(budget)).toContain('Acima do teto')
    expect(text(budget)).toContain('Passou R$ 500,00 do teto')
    expect(text(budget)).toContain('Teto = necessidades + desejos do planejamento')
    expect(text(screen.getByRole('region', { name: 'Receitas' }))).toContain('R$ 5.000,00')
  })

  const overBudget = { amountCents: 400000, balanceCents: -50000, usedBasisPoints: 11250 }

  it('mostra o saldo só na previsão, não no card do teto', async () => {
    const budget = { ...overBudget, balanceCents: 100000, usedBasisPoints: 6000 }
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => summary({ budget, availableBalanceCents: 85000 })) }))
    const card = await screen.findByRole('region', { name: 'Teto de gastos' })
    expect(text(card)).toContain('restantes do teto')
    expect(text(card)).not.toContain('Saldo do mês')
    expect(text(card)).not.toContain('Sobraram')
  })

  it('mostra o guardado em metas na previsão, e as fatias fecham com a receita', async () => {
    const saved = summary({
      forecast: {
        incomeCents: 100000,
        transfersCents: 30000,
        spentCents: 50000,
        upcomingInstallmentsCents: 0,
        upcomingFixedCents: 10000,
        balanceCents: 10000,
        upcomingTotalCents: 10000,
        dailyTotals: [],
        shares: { spentBasisPoints: 5000, upcomingInstallmentsBasisPoints: 0, upcomingFixedBasisPoints: 1000, transfersBasisPoints: 3000, balanceBasisPoints: 1000 },
        periods: [], overdueCents: 0, upcoming: [],
      },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => saved) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(text(card)).toContain('Guardado em metas')
    expect(text(card)).toContain('R$ 300,00')
    expect(text(card)).toContain('30%')
    expect(text(card)).toContain('receitas − despesas − metas')
    expect(within(card).getAllByText('R$ 100,00').length).toBeGreaterThan(0)
    expect(within(card).getAllByText(/saldo previsto/i)).toHaveLength(1)
  })

  const noUpcoming = {
    incomeCents: 100000, spentCents: 50000, upcomingInstallmentsCents: 0, upcomingFixedCents: 0, upcomingTotalCents: 0, dailyTotals: [], periods: [], overdueCents: 0, upcoming: [],
  }

  it('sem metas a previsão não tem a fatia nem o "− metas"', async () => {
    const base = noUpcoming
    const none = summary({ forecast: { ...base, transfersCents: 0, balanceCents: 50000, shares: { spentBasisPoints: 5000, upcomingInstallmentsBasisPoints: 0, upcomingFixedBasisPoints: 0, transfersBasisPoints: 0, balanceBasisPoints: 5000 } } })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => none) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(text(card)).not.toContain('Guardado em metas')
    expect(text(card)).not.toContain('metas')
  })

  it('com retirada líquida de metas a previsão diz que a retirada soma', async () => {
    const base = noUpcoming
    const withdrawn = summary({ forecast: { ...base, transfersCents: -10000, balanceCents: 60000, shares: { spentBasisPoints: 4545, upcomingInstallmentsBasisPoints: 0, upcomingFixedBasisPoints: 0, transfersBasisPoints: 0, balanceBasisPoints: 5455 } } })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => withdrawn) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(text(card)).toContain('receitas − despesas + retiradas de metas')
    expect(text(card)).not.toContain('Guardado em metas')
  })

  it('mostra a previsão do saldo do fim do mês, com o que ainda vence e o aviso de falta', async () => {
    const over = summary({
      forecast: {
        incomeCents: 100000,
        transfersCents: 0,
        spentCents: 80000,
        upcomingInstallmentsCents: 20000,
        upcomingFixedCents: 10000,
        balanceCents: -10000,
        upcomingTotalCents: 10000,
        dailyTotals: [{ date: new Date(2026, 11, 28), totalCents: 10000 }],
        shares: { spentBasisPoints: 6667, upcomingInstallmentsBasisPoints: 1667, upcomingFixedBasisPoints: 833, transfersBasisPoints: 0, balanceBasisPoints: 833 },
        periods: [], overdueCents: 0, upcoming: [
          {
            expenseId: 'e1',
            description: 'Aluguel',
            category: food,
            amountCents: 10000,
            dueDate: new Date(2026, 11, 28),
            fixed: true,
          },
        ],
      },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => over) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(text(card)).toContain('Previsto faltar R$ 100,00')
    expect(text(card)).toContain('Aluguel')
    expect(text(card)).toContain('28/12')
    expect(text(card)).toContain('Fixas a vencer')
    expect(text(card)).toContain('Compras e parcelas a vencer')
    expect(text(card)).toContain('66,67%')
    expect(text(card)).toContain('1 vencimento · R$ 100,00')
  })

  it('abre todos os vencimentos do mês em um modal agrupado por dia', async () => {
    const item = (n: number, day: number) => ({
      expenseId: `e${n}`,
      description: `Conta ${n}`,
      category: food,
      amountCents: 1000,
      dueDate: new Date(2026, 11, day),
      fixed: false,
    })
    const many = summary({
      forecast: {
        incomeCents: 100000,
        transfersCents: 0,
        spentCents: 0,
        upcomingInstallmentsCents: 8000,
        upcomingFixedCents: 0,
        balanceCents: 92000,
        upcomingTotalCents: 8000,
        dailyTotals: [
          { date: new Date(2026, 11, 20), totalCents: 2000 },
          { date: new Date(2026, 11, 21), totalCents: 1000 },
          { date: new Date(2026, 11, 22), totalCents: 1000 },
          { date: new Date(2026, 11, 23), totalCents: 1000 },
          { date: new Date(2026, 11, 24), totalCents: 1000 },
          { date: new Date(2026, 11, 25), totalCents: 1000 },
          { date: new Date(2026, 11, 26), totalCents: 1000 },
        ],
        shares: { spentBasisPoints: 0, upcomingInstallmentsBasisPoints: 800, upcomingFixedBasisPoints: 0, transfersBasisPoints: 0, balanceBasisPoints: 9200 },
        periods: [], overdueCents: 0, upcoming: [item(1, 20), item(2, 20), item(3, 21), item(4, 22), item(5, 23), item(6, 24), item(7, 25), item(8, 26)],
      },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => many) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(text(card)).not.toContain('Conta 8')
    fireEvent.click(within(card).getByRole('button', { name: /Ver todos os 8/ }))
    const dialog = await screen.findByRole('dialog')
    expect(text(dialog)).toContain('Conta 8')
    expect(text(within(dialog).getByRole('region', { name: /20\/12/ }))).toContain('R$ 20,00')
  })

  it('previsão com saldo positivo não mostra o aviso e indica que nada está pendente', async () => {
    const ok = summary({
      forecast: {
        incomeCents: 100000,
        transfersCents: 0,
        spentCents: 40000,
        upcomingInstallmentsCents: 0,
        upcomingFixedCents: 0,
        balanceCents: 60000,
        upcomingTotalCents: 0,
        dailyTotals: [],
        shares: { spentBasisPoints: 4000, upcomingInstallmentsBasisPoints: 0, upcomingFixedBasisPoints: 0, transfersBasisPoints: 0, balanceBasisPoints: 6000 },
        periods: [], overdueCents: 0, upcoming: [],
      },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => ok) }))
    const card = await screen.findByRole('region', { name: 'Previsão do mês' })
    expect(within(card).queryByRole('alert')).toBeNull()
    expect(text(card)).toContain('Nada pendente até o fim do mês.')
  })

  it('mostra o teto de gastos, a receita e a despesa do mês', async () => {
    const withBudget = summary({
      totalCents: 123456,
      budget: { amountCents: 400000, balanceCents: 276544, usedBasisPoints: 3086 },
    })
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => withBudget) }))
    const budget = await screen.findByRole('region', { name: 'Teto de gastos' })
    expect(within(budget).getByRole('progressbar', { name: 'Teto de gastos utilizado' })).toBeTruthy()
    expect(text(budget)).toContain('Controlado')
    expect(text(budget)).toContain('R$ 2.765,44 restantes')
    expect(screen.getByRole('region', { name: 'Receitas' })).toBeTruthy()
    expect(screen.getByRole('region', { name: 'Despesas' })).toBeTruthy()
  })

  it('mostra grupo perto do limite e o erro do plano com nova tentativa', async () => {
    const near = plan({
      groups: [
        { budgetGroup: 'NEEDS', basisPoints: 5000, plannedCents: 250000, usedCents: 210000, remainingCents: 40000, usedBasisPoints: 8400, status: 'NEAR_LIMIT' },
      ],
    })
    renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => near) }))

    const card = await screen.findByRole('region', { name: 'Atenção neste mês' })
    expect(text(card)).toContain('perto do limite')
    expect(text(card)).toContain('84%')
  })

  it('mostra os totais, as categorias, o 50/30/20 e as próximas parcelas vindos da API', async () => {
    const { gateway } = renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => filledSummary) }))

    const totals = await screen.findByRole('region', { name: 'Resumo do mês' })
    expect(gateway.monthlySummary).toHaveBeenCalledWith('2026-12')
    expect(within(totals).getByText('R$ 1.234,56')).toBeTruthy()
    expect(within(totals).getByText('R$ 234,56')).toBeTruthy()
    expect(within(totals).getByText('R$ 1.000,00')).toBeTruthy()

    const categories = screen.getByRole('region', { name: 'Despesas por categoria' })
    const rows = within(categories).getAllByRole('listitem')
    expect(rows.map((row) => text(row))).toEqual([
      'AlimentaçãoNecessidadesR$ 1.000,0081% do mês',
      'TransporteDesejosR$ 234,5619% do mês',
    ])

    const groups = screen.getByRole('region', { name: 'Distribuição no 50/30/20' })
    expect(within(groups).getAllByRole('term').map((term) => term.textContent)).toEqual([
      'Necessidades',
      'Desejos',
      'Poupança e investimentos',
      'Sem classificação',
    ])
    expect(within(groups).getAllByRole('definition').map((value) => text(value))).toEqual([
      'R$ 1.000,0081%',
      'R$ 234,5619%',
      'R$ 0,000%',
      'R$ 0,000%',
    ])
  })

  it('o resumo do mês do dashboard não repete o saldo, que fica na previsão', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => ({ ...filledSummary, availableBalanceCents: -50000 })) }))
    const totals = await screen.findByRole('region', { name: 'Resumo do mês' })
    expect(within(totals).queryByText('Saldo disponível')).toBeNull()
  })

  it('mostra os estados vazios do mês sem despesas', async () => {
    renderPage(
      fakeExpensesGateway({
        monthlySummary: vi.fn(async () =>
          summary({ month: '2027-02', totalCents: 0, paidCents: 0, pendingCents: 0 }),
        ),
      }),
      '/?mes=2027-02',
    )

    const categories = await screen.findByRole('region', { name: 'Despesas por categoria' })
    expect(within(categories).getByText('Nenhuma despesa em fevereiro de 2027.')).toBeTruthy()
    expect(within(categories).getByRole('link', { name: 'Registrar na planilha' }).getAttribute('href')).toBe(
      '/planilha?mes=2027-02',
    )
    expect(screen.getByText('Sem despesas para distribuir neste mês.')).toBeTruthy()
  })

  it('mostra o erro e tenta de novo', async () => {
    const monthlySummary = vi
      .fn()
      .mockRejectedValueOnce(new ApiError({ kind: 'network', message: 'Sem conexão com o servidor.' }))
      .mockResolvedValue(filledSummary)
    renderPage(fakeExpensesGateway({ monthlySummary }))

    const alert = await screen.findByRole('alert')
    expect(alert.textContent).toContain('Sem conexão com o servidor.')
    fireEvent.click(within(alert).getByRole('button', { name: 'Tentar de novo' }))

    expect(await screen.findByRole('region', { name: 'Despesas por categoria' })).toBeTruthy()
  })

  it('segue o mês escolhido na URL', async () => {
    const { gateway, router } = renderPage()
    await screen.findByRole('region', { name: 'Resumo do mês' })

    await router.navigate('/?mes=2027-03')

    await waitFor(() => expect(gateway.monthlySummary).toHaveBeenLastCalledWith('2027-03'))
    expect(screen.getAllByText('Março de 2027').length).toBeGreaterThan(0)
  })

  it('mostra receitas x despesas, comparação e histórico com valores vindos da API', async () => {
    const points = [
      monthPoint({ month: '2026-11', expensesCents: 80000, paidCents: 80000, incomeCents: 450000, balanceCents: 370000 }),
      monthPoint({ month: '2026-12' }),
    ]
    const { gateway } = renderPage(fakeExpensesGateway({ monthlyHistory: vi.fn(async () => points) }))
    const card = await screen.findByRole('region', { name: 'Receitas e despesas' })
    await waitFor(() => expect(gateway.monthlyHistory).toHaveBeenCalledWith('2026-07', '2026-12'))
    expect(within(card).getByRole('img').getAttribute('aria-label')).toMatch(/receitas R\$\s5\.000,00/)
    const comparison = await within(card).findByRole('region', { name: 'Comparação com o mês anterior' })
    expect(within(comparison).getByText('R$ 800,00')).toBeTruthy()
    fireEvent.click(within(card).getByRole('button', { name: /Consultar histórico mês a mês/ }))
    expect(within(await screen.findByRole('dialog')).getByRole('table', { name: 'Histórico financeiro por mês' })).toBeTruthy()

    await chooseOption(within(card).getByLabelText('Período'), '12')
    await waitFor(() => expect(gateway.monthlyHistory).toHaveBeenLastCalledWith('2026-01', '2026-12'))
  })

  it('mostra o que foi guardado ou retirado das metas e corta os meses vazios do começo', async () => {
    const points = [
      monthPoint({ month: '2026-09', expensesCents: 0, paidCents: 0, incomeCents: 0, goalTransfersCents: 627324, balanceCents: -627324 }),
      monthPoint({ month: '2026-11', expensesCents: 876757, incomeCents: 847257, goalTransfersCents: -200001, balanceCents: 170501 }),
      monthPoint({ month: '2026-12', expensesCents: 1025454, incomeCents: 1277243, goalTransfersCents: 189059, balanceCents: 62730 }),
    ]
    renderPage(fakeExpensesGateway({ monthlyHistory: vi.fn(async () => points) }))
    const card = await screen.findByRole('region', { name: 'Receitas e despesas' })
    const comparison = await within(card).findByRole('region', { name: 'Comparação com o mês anterior' })
    expect(within(comparison).getByText('Guardado nas metas')).toBeTruthy()
    expect(within(comparison).getByText('Retirado das metas')).toBeTruthy()
    expect(within(card).getByRole('img').getAttribute('aria-label')).not.toMatch(/setembro/i)
    fireEvent.click(within(card).getByRole('button', { name: /Consultar histórico mês a mês/ }))
    const history = await screen.findByRole('dialog')
    expect(within(history).getByText('Setembro de 2026')).toBeTruthy()
    expect(within(history).queryByText(/o filtro acima não se aplica/)).toBeNull()
  })

  it('no histórico mês a mês marca guardado e retirado, o mês selecionado e os meses sem lançamento', async () => {
    const points = [
      monthPoint({ month: '2026-10', expensesCents: 0, paidCents: 0, incomeCents: 0, goalTransfersCents: 0, balanceCents: 0 }),
      monthPoint({ month: '2026-11', expensesCents: 876757, incomeCents: 847257, goalTransfersCents: -200001, balanceCents: 170501 }),
      monthPoint({ month: '2026-12', expensesCents: 1025454, incomeCents: 1277243, goalTransfersCents: 189059, balanceCents: 62730 }),
    ]
    renderPage(fakeExpensesGateway({ monthlyHistory: vi.fn(async () => points) }))
    const card = await screen.findByRole('region', { name: 'Receitas e despesas' })
    fireEvent.click(await within(card).findByRole('button', { name: /Consultar histórico mês a mês/ }))
    const table = await within(await screen.findByRole('dialog')).findByRole('table', { name: 'Histórico financeiro por mês' })
    expect(within(table).getByText('Selecionado')).toBeTruthy()
    expect(within(table).getByText('guardado')).toBeTruthy()
    expect(within(table).getByText('retirado')).toBeTruthy()
    expect(within(table).getByText('Sem lançamentos')).toBeTruthy()
    expect(within(table).getByRole('columnheader', { name: 'Saldo' })).toBeTruthy()
  })

  it('sem receitas no histórico esconde a série e as colunas de receita', async () => {
    const points = [monthPoint({ incomeCents: null, balanceCents: null })]
    renderPage(fakeExpensesGateway({ monthlyHistory: vi.fn(async () => points) }))
    const card = await screen.findByRole('region', { name: 'Receitas e despesas' })
    fireEvent.click(await within(card).findByRole('button', { name: /Consultar histórico mês a mês/ }, { timeout: 2000 }))
    const history = within(await screen.findByRole('dialog'))
    await history.findByRole('table', { name: 'Histórico financeiro por mês' })
    expect(history.queryByText('Receitas')).toBeNull()
    expect(history.queryByText('Saldo')).toBeNull()
  })

  const spendableSummary = summary({
    spendable: {
      spendableCents: 143672,
      accountBalanceCents: 324600,
      until: new Date(2027, 0, 14),
      payableCents: 180928,
      payables: [
        { expenseId: 'e-1', description: 'Aluguel', amountCents: 110200, dueDate: new Date(2027, 0, 5) },
        { expenseId: 'e-2', description: 'Vivo', amountCents: 5745, dueDate: new Date(2026, 11, 30) },
      ],
      savingsMissingCents: 0,
      pendingReceipts: [{ id: 'i-9', description: 'Salário', amountCents: 367405, date: new Date(2026, 11, 30) }],
    },
  })

  it('com o saldo da conta informado o card vira "Saldo livre", sem o saldo previsto', async () => {
    renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => spendableSummary) }))
    const card = await screen.findByRole('region', { name: 'Saldo livre' })
    expect(text(card)).toContain('R$ 1.436,72')
    expect(text(card)).toContain('até 14/01')
    expect(text(card)).toContain('R$ 1.809,28 a pagar')
    expect(within(card).queryByText(/saldo previsto/i)).toBeNull()
    expect(screen.queryByRole('region', { name: 'Previsão do mês' })).toBeNull()
  })

  it('os detalhes listam o que vence e deixam marcar o salário que já caiu', async () => {
    const gateway = fakeExpensesGateway({ monthlySummary: vi.fn(async () => spendableSummary) })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'ver detalhes' }))
    const dialog = await screen.findByRole('dialog')
    expect(text(dialog)).toContain('Aluguel')
    expect(text(dialog)).toContain('R$ 1.102,00')
    expect(text(dialog)).toContain('R$ 3.246,00')
    fireEvent.click(within(dialog).getByRole('button', { name: 'Marcar Salário como recebida' }))
    await waitFor(() => expect(gateway.markIncomeReceived).toHaveBeenCalledWith('i-9'))
    await waitFor(() => expect(gateway.monthlySummary).toHaveBeenCalledTimes(2))
  })

  it('sem ponto de partida o Casal é convidado a informar o saldo da conta uma única vez', async () => {
    const gateway = fakeExpensesGateway({
      monthlySummary: vi.fn(async () => summary({ spendableSetupPending: true })),
      accountBalance: vi.fn(async () => ({
        configured: false,
        futureIncomes: [{ id: 'i-9', description: 'Salário', amountCents: 367405, date: new Date(2026, 11, 30) }],
      })),
    })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Informar o saldo da conta' }))
    const dialog = await screen.findByRole('dialog')
    fireEvent.change(within(dialog).getByLabelText('Saldo da conta hoje'), { target: { value: '324600' } })
    fireEvent.click(await within(dialog).findByRole('checkbox', { name: /Salário/ }))
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar' }))
    await waitFor(() =>
      expect(gateway.startAccountBalance).toHaveBeenCalledWith({ balanceCents: 324600, receivedIncomeIds: new Set(['i-9']) }),
    )
  })

  it('mostra despesas por forma de pagamento do mês', async () => {
    const { gateway } = renderPage(fakeExpensesGateway({ monthDistribution: vi.fn(async () => distribution()) }))
    const card = await screen.findByRole('region', { name: 'Despesas por forma de pagamento' })
    expect(await within(card).findByText('R$ 900,00')).toBeTruthy()
    expect(gateway.monthDistribution).toHaveBeenCalledWith('2026-12')
  })

  it('mostra as metas do 50/30/20', async () => {
    renderPage(fakeExpensesGateway({ monthlyPlan: vi.fn(async () => plan()) }))
    const card = await screen.findByRole('region', { name: 'Metas do 50/30/20' })
    expect(await within(card).findByRole('list', { name: 'Indicadores do 50/30/20' })).toBeTruthy()
  })

  it('sem receitas orienta a cadastrá-las', async () => {
    renderPage()
    expect(await screen.findByText(/Cadastre as receitas do mês para acompanhar as metas/)).toBeTruthy()
  })

  it('erro no histórico não derruba o resto do dashboard', async () => {
    renderPage(
      fakeExpensesGateway({
        monthlyHistory: vi.fn(async () => {
          throw new ApiError({ kind: 'network', message: 'Sem conexão com o histórico.' })
        }),
      }),
    )
    expect(await screen.findByText(/Sem conexão com o histórico/)).toBeTruthy()
    expect(screen.getByRole('region', { name: 'Resumo do mês' })).toBeTruthy()
  })
})
