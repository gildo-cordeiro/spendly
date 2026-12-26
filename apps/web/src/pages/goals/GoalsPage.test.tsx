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
  registeredBy: 'u-1',
  registeredByName: 'Gildo',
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
