import type { Goal, GoalContribution, GoalDetail } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { MascotGatewayContext } from '../../mascot/mascotGateway'
import { signedInSession } from '../../test/fakeAuth'
import { fakeMascotGateway } from '../../test/fakeMascot'
import { GoalsPage } from './GoalsPage'
import { type GoalsGateway, GoalsGatewayContext } from './goalsGateway'

const trip: Goal = {
  id: 'g-1',
  name: 'Viagem',
  targetCents: 100000,
  deadline: new Date(2027, 5, 1),
  emergencyReserve: false,
  reserveTargetMonths: null,
  monthlyEssentialCents: null,
  coverageMonthsHundredths: null,
  savedCents: 25000,
  remainingCents: 75000,
  progressBasisPoints: 2500,
  status: 'IN_PROGRESS',
  archived: false,
  createdAt: new Date(2026, 11, 1),
}

const contribution: GoalContribution = {
  id: 'c-1',
  amountCents: 25000,
  date: new Date(2026, 11, 2),
  note: null,
  kind: 'DEPOSIT',
  registeredBy: 'u-1',
  registeredByName: 'Gildo',
  automatic: false,
  createdAt: new Date(2026, 11, 2),
}

function detail(goal: Goal = trip, contributions: GoalContribution[] = [contribution]): GoalDetail {
  return { goal, contributions }
}

function fakeGateway(overrides: Partial<GoalsGateway> = {}): GoalsGateway {
  return {
    list: vi.fn(async () => [trip]),
    get: vi.fn(async () => detail()),
    create: vi.fn(async () => detail()),
    update: vi.fn(async () => detail()),
    archive: vi.fn(async () => detail({ ...trip, archived: true })),
    unarchive: vi.fn(async () => detail()),
    contribute: vi.fn(async () => detail()),
    withdraw: vi.fn(async () => detail()),
    removeContribution: vi.fn(async () => detail(trip, [])),
    adjustYield: vi.fn(async () => detail()),
    setContributionKind: vi.fn(async () => detail()),
    ...overrides,
  }
}

function renderPage(gateway: GoalsGateway) {
  const router = createMemoryRouter([{ path: '/metas', element: <GoalsPage /> }], { initialEntries: ['/metas'] })
  render(
    <AuthProvider session={signedInSession()}>
      <MascotGatewayContext value={fakeMascotGateway()}>
        <GoalsGatewayContext value={gateway}>
          <RouterProvider router={router} />
        </GoalsGatewayContext>
      </MascotGatewayContext>
    </AuthProvider>,
  )
}

describe('metas', () => {
  it('mostra o progresso vindo da API', async () => {
    renderPage(fakeGateway())
    const bar = await screen.findByRole('progressbar', { name: 'Progresso de Viagem' })
    expect(bar.getAttribute('aria-valuenow')).toBe('25')
    expect(screen.getByText(/Faltam/)).toBeTruthy()
    expect(screen.getByText('Em andamento · prazo 01/06/2027')).toBeTruthy()
  })

  it('sem metas convida a criar a primeira', async () => {
    renderPage(fakeGateway({ list: vi.fn(async () => []) }))
    expect(await screen.findByText('Nenhuma meta por aqui ainda. Que tal criar a primeira?')).toBeTruthy()
    expect((await screen.findByAltText('Seu mascote')).getAttribute('src')).toBe('/mascots/penny/lilac/acenando.webp')
  })

  it('cria uma meta em centavos', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    await screen.findByText('Viagem')
    fireEvent.click(screen.getByRole('button', { name: 'Nova meta' }))
    expect(screen.getByRole('dialog', { name: 'Nova meta' })).toBeTruthy()
    fireEvent.change(screen.getByLabelText('Nome da meta'), { target: { value: 'Reserva' } })
    fireEvent.change(screen.getByLabelText('Valor da meta'), { target: { value: '500000' } })
    fireEvent.click(screen.getByRole('button', { name: 'Salvar meta' }))
    await waitFor(() => expect(gateway.create).toHaveBeenCalledWith({ name: 'Reserva', targetCents: 500000, deadline: null }))
    expect(await screen.findByText('Meta criada.')).toBeTruthy()
  })

  it('mostra o erro dentro do modal quando criar a meta falha', async () => {
    const gateway = fakeGateway({
      create: vi.fn(async () => {
        throw new ApiError({ kind: 'request', message: 'Meta inválida.', code: undefined })
      }),
    })
    renderPage(gateway)
    await screen.findByText('Viagem')
    fireEvent.click(screen.getByRole('button', { name: 'Nova meta' }))
    const dialog = screen.getByRole('dialog', { name: 'Nova meta' })
    fireEvent.change(within(dialog).getByLabelText('Nome da meta'), { target: { value: 'Reserva' } })
    fireEvent.change(within(dialog).getByLabelText('Valor da meta'), { target: { value: '500000' } })
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar meta' }))
    expect(await within(dialog).findByText('Meta inválida.')).toBeTruthy()
  })

  it('guarda dinheiro na meta', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Guardar' }))
    const form = await screen.findByRole('form', { name: 'Novo aporte em Viagem' })
    fireEvent.change(within(form).getByLabelText('Valor a guardar'), { target: { value: '5000' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Guardar' }))
    await waitFor(() =>
      expect(gateway.contribute).toHaveBeenCalledWith('g-1', { amountCents: 5000, date: expect.any(Date) }),
    )
    expect(await screen.findByText('Valor guardado. O saldo do mês foi reduzido.')).toBeTruthy()
  })

  it('lista as movimentações e remove uma', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Movimentações' }))
    const list = await screen.findByRole('list', { name: 'Movimentações de Viagem' })
    expect(within(list).getByText(/Gildo/)).toBeTruthy()
    expect(within(list).getByText('Depósito')).toBeTruthy()
    fireEvent.click(within(list).getByRole('button', { name: /Remover aporte/ }))
    await waitFor(() => expect(gateway.removeContribution).toHaveBeenCalledWith('g-1', 'c-1'))
    expect(await screen.findByText('Nenhuma movimentação ainda.')).toBeTruthy()
  })

  it('retira dinheiro da meta com motivo', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Retirar' }))
    const form = await screen.findByRole('form', { name: 'Retirar de Viagem' })
    fireEvent.change(within(form).getByLabelText('Valor a retirar'), { target: { value: '8000' } })
    fireEvent.change(within(form).getByLabelText('Motivo (opcional)'), { target: { value: 'Conserto do carro' } })
    fireEvent.click(within(form).getByRole('button', { name: 'Retirar' }))
    await waitFor(() =>
      expect(gateway.withdraw).toHaveBeenCalledWith('g-1', { amountCents: 8000, date: expect.any(Date), note: 'Conserto do carro' }),
    )
    expect(await screen.findByText('Valor retirado. O saldo do mês aumentou.')).toBeTruthy()
  })

  it('não deixa retirar mais do que o guardado', async () => {
    renderPage(fakeGateway())
    fireEvent.click(await screen.findByRole('button', { name: 'Retirar' }))
    const form = await screen.findByRole('form', { name: 'Retirar de Viagem' })
    fireEvent.change(within(form).getByLabelText('Valor a retirar'), { target: { value: '25001' } })
    expect((within(form).getByRole('button', { name: 'Retirar' }) as HTMLButtonElement).disabled).toBe(true)
  })

  it('mostra a cobertura da reserva de emergência', async () => {
    const reserve: Goal = {
      ...trip,
      id: 'g-2',
      name: 'Reserva de emergência',
      emergencyReserve: true,
      reserveTargetMonths: 6,
      monthlyEssentialCents: 366667,
      coverageMonthsHundredths: 342,
      targetCents: 2200002,
      savedCents: 1254000,
    }
    renderPage(fakeGateway({ list: vi.fn(async () => [reserve]) }))
    expect(await screen.findByText('3,4 meses')).toBeTruthy()
    expect(screen.getByLabelText('Reserva de emergência', { selector: 'svg' })).toBeTruthy()
  })

  it('etiqueta cada movimentação como depósito, retirada ou rendimento', async () => {
    const withdrawal: GoalContribution = { ...contribution, id: 'c-2', amountCents: -8000, kind: 'WITHDRAWAL' }
    const yielded: GoalContribution = { ...contribution, id: 'c-3', amountCents: 29472, kind: 'YIELD' }
    renderPage(fakeGateway({ get: vi.fn(async () => detail(trip, [yielded, withdrawal, contribution])) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Movimentações' }))
    const list = await screen.findByRole('list', { name: 'Movimentações de Viagem' })
    expect(within(list).getByText('Rendimento')).toBeTruthy()
    expect(within(list).getByText('Retirada')).toBeTruthy()
    expect(within(list).getByText('Depósito')).toBeTruthy()
    expect(within(list).getByText('R$ 80,00')).toBeTruthy()
  })

  describe('rendimento da reserva', () => {
    const reserve: Goal = {
      ...trip,
      id: 'g-2',
      name: 'Reserva',
      emergencyReserve: true,
      reserveTargetMonths: 6,
      cdiPercent: 100,
      savedCents: 603991,
      yieldEstimate: {
        sinceDate: new Date(2026, 11, 26),
        grossCents: 6470,
        iofCents: 0,
        irCents: 1456,
        netCents: 5014,
        cdiPercent: 100,
        cdiAnnualBasisPoints: 1365,
        ratesUpTo: new Date(2027, 0, 23),
      },
    }
    const reserveGateway = (overrides: Partial<GoalsGateway> = {}) =>
      fakeGateway({ list: vi.fn(async () => [reserve]), get: vi.fn(async () => detail(reserve)), ...overrides })

    it('mostra o rendimento estimado numa linha discreta e o cálculo nos detalhes', async () => {
      renderPage(reserveGateway())
      expect(await screen.findByText(/Rendimento estimado/)).toBeTruthy()
      expect(screen.getByText('+ R$ 50,14')).toBeTruthy()
      expect(screen.queryByText('Rendimento bruto')).toBeNull()
      fireEvent.click(screen.getByRole('button', { name: 'Detalhes' }))
      const dialog = await screen.findByRole('dialog', { name: 'Rendimento da reserva' })
      expect(within(dialog).getByText('R$ 64,70')).toBeTruthy()
      expect(within(dialog).getByText('− R$ 14,56')).toBeTruthy()
      expect(within(dialog).getByText(/13,65% ao ano/)).toBeTruthy()
    })

    it('não mostra a linha em meta comum nem sem estimativa', async () => {
      renderPage(fakeGateway({ list: vi.fn(async () => [trip, { ...reserve, id: 'g-3', yieldEstimate: undefined }]) }))
      await screen.findByText('Viagem')
      expect(screen.queryByText(/Rendimento estimado/)).toBeNull()
    })

    it('salva o percentual do CDI da caixinha', async () => {
      const gateway = reserveGateway()
      renderPage(gateway)
      fireEvent.click(await screen.findByRole('button', { name: 'Detalhes' }))
      const dialog = await screen.findByRole('dialog', { name: 'Rendimento da reserva' })
      fireEvent.change(within(dialog).getByLabelText('Quanto do CDI a caixinha rende (%)'), { target: { value: '90' } })
      fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar' }))
      await waitFor(() =>
        expect(gateway.update).toHaveBeenCalledWith('g-2', {
          name: 'Reserva',
          targetCents: 100000,
          deadline: trip.deadline,
          reserveTargetMonths: 6,
          cdiPercent: 90,
        }),
      )
    })

    it('ajusta ao saldo real do banco', async () => {
      const gateway = reserveGateway()
      renderPage(gateway)
      fireEvent.click(await screen.findByRole('button', { name: 'Detalhes' }))
      fireEvent.click(await screen.findByRole('button', { name: 'Ajustar ao saldo real' }))
      const form = await screen.findByRole('form', { name: 'Ajustar ao saldo real' })
      fireEvent.change(within(form).getByLabelText('Saldo no banco hoje'), { target: { value: '608130' } })
      expect(within(form).getByText('+ R$ 41,39')).toBeTruthy()
      fireEvent.click(within(form).getByRole('button', { name: 'Confirmar ajuste' }))
      await waitFor(() =>
        expect(gateway.adjustYield).toHaveBeenCalledWith('g-2', { balanceCents: 608130, date: expect.any(Date) }),
      )
      expect(await screen.findByText('Reserva ajustada ao saldo do banco.')).toBeTruthy()
    })

    it('avisa que ajustar para menos só diminui a reserva', async () => {
      renderPage(reserveGateway())
      fireEvent.click(await screen.findByRole('button', { name: 'Detalhes' }))
      fireEvent.click(await screen.findByRole('button', { name: 'Ajustar ao saldo real' }))
      const form = await screen.findByRole('form', { name: 'Ajustar ao saldo real' })
      fireEvent.change(within(form).getByLabelText('Saldo no banco hoje'), { target: { value: '600000' } })
      expect(within(form).getByText('− R$ 39,91')).toBeTruthy()
      expect(within(form).getByText('A reserva diminui e o saldo do mês não muda.')).toBeTruthy()
    })

    it('confere com o banco o rendimento lançado sozinho', async () => {
      const automatic: GoalContribution = {
        ...contribution,
        id: 'c-2',
        amountCents: 5830,
        date: new Date(2026, 11, 31),
        kind: 'YIELD',
        automatic: true,
      }
      const gateway = reserveGateway({ get: vi.fn(async () => detail(reserve, [automatic])) })
      renderPage(gateway)
      fireEvent.click(await screen.findByRole('button', { name: 'Movimentações' }))
      expect(await screen.findByText('Automático')).toBeTruthy()
      fireEvent.click(screen.getByRole('button', { name: /Conferir rendimento de .*58,30 com o banco/ }))
      const dialog = await screen.findByRole('dialog', { name: 'Conferir rendimento de dezembro' })
      expect(within(dialog).getByText('+ R$ 58,30')).toBeTruthy()
      fireEvent.click(within(dialog).getByRole('button', { name: 'Está certo' }))
      await waitFor(() => expect(screen.queryByRole('dialog', { name: 'Conferir rendimento de dezembro' })).toBeNull())
      expect(gateway.adjustYield).not.toHaveBeenCalled()
    })

    it('marca um depósito da reserva como rendimento', async () => {
      const gateway = reserveGateway()
      renderPage(gateway)
      fireEvent.click(await screen.findByRole('button', { name: 'Movimentações' }))
      fireEvent.click(await screen.findByRole('button', { name: /Marcar .*250,00 como rendimento/ }))
      await waitFor(() => expect(gateway.setContributionKind).toHaveBeenCalledWith('g-2', 'c-1', { kind: 'YIELD' }))
    })
  })

  it('cria a reserva de emergência com 6 meses', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    await screen.findByText('Viagem')
    fireEvent.click(screen.getByRole('button', { name: 'Nova meta' }))
    const dialog = screen.getByRole('dialog', { name: 'Nova meta' })
    fireEvent.change(within(dialog).getByLabelText('Nome da meta'), { target: { value: 'Reserva' } })
    fireEvent.click(within(dialog).getByRole('switch', { name: 'Esta é a reserva de emergência' }))
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar meta' }))
    await waitFor(() =>
      expect(gateway.create).toHaveBeenCalledWith({ name: 'Reserva', deadline: null, emergencyReserve: true, reserveTargetMonths: 6 }),
    )
  })

  it('bloqueia a segunda reserva do perfil', async () => {
    const reserve: Goal = { ...trip, id: 'g-2', name: 'Reserva', emergencyReserve: true, reserveTargetMonths: 6 }
    renderPage(fakeGateway({ list: vi.fn(async () => [reserve]) }))
    await screen.findByText('Reserva')
    fireEvent.click(screen.getByRole('button', { name: 'Nova meta' }))
    const toggle = within(screen.getByRole('dialog', { name: 'Nova meta' })).getByRole('switch', { name: 'Esta é a reserva de emergência' })
    expect((toggle as HTMLButtonElement).disabled).toBe(true)
  })

  it('arquiva a meta e mostra o erro da API quando falha', async () => {
    const gateway = fakeGateway({
      archive: vi.fn(async () => {
        throw new ApiError({ kind: 'request', message: 'Meta arquivada não aceita aportes.', code: undefined })
      }),
    })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Arquivar Viagem' }))
    expect((await screen.findByRole('alert')).textContent).toContain('Meta arquivada não aceita aportes.')
  })

  it('mostra metas arquivadas só quando pedido', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    await screen.findByText('Viagem')
    expect(gateway.list).toHaveBeenLastCalledWith(false)
    fireEvent.click(screen.getByRole('switch', { name: 'Mostrar arquivadas' }))
    await waitFor(() => expect(gateway.list).toHaveBeenLastCalledWith(true))
  })

  it('limita a barra a 100% quando o progresso passa da meta', async () => {
    const done: Goal = { ...trip, savedCents: 130000, remainingCents: 0, progressBasisPoints: 10000, status: 'ACHIEVED' }
    renderPage(fakeGateway({ list: vi.fn(async () => [done]) }))
    const bar = await screen.findByRole('progressbar', { name: 'Progresso de Viagem' })
    expect(bar.getAttribute('aria-valuenow')).toBe('100')
    expect(screen.getByText('Meta atingida · prazo 01/06/2027')).toBeTruthy()
    expect(screen.queryByText(/Faltam/)).toBeNull()
  })

  it('edita a meta', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Editar Viagem' }))
    fireEvent.change(screen.getByLabelText('Nome da meta'), { target: { value: 'Viagem ao Chile' } })
    fireEvent.click(screen.getByRole('button', { name: 'Salvar meta' }))
    await waitFor(() =>
      expect(gateway.update).toHaveBeenCalledWith('g-1', { name: 'Viagem ao Chile', targetCents: 100000, deadline: expect.any(Date) }),
    )
    expect(await screen.findByText('Meta salva.')).toBeTruthy()
  })

  it('mostra o erro quando a lista não carrega', async () => {
    renderPage(
      fakeGateway({
        list: vi.fn(async () => {
          throw new ApiError({ kind: 'network', message: 'Sem conexão.' })
        }),
      }),
    )
    expect(await screen.findByText('Sem conexão.')).toBeTruthy()
  })
})
