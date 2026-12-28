import { act, fireEvent, render } from '@testing-library/react'
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from 'vitest'
import { formatBrl } from '../../lib/money'
import { CountUp } from './CountUp'
import { DonutChart } from './DonutChart'
import { MonthlyBarsChart } from './MonthlyBarsChart'

describe('CountUp', () => {
  const originalMatchMedia = globalThis.matchMedia

  afterEach(() => {
    vi.useRealTimers()
    vi.stubGlobal('matchMedia', originalMatchMedia)
  })

  it('mostra o valor final de uma vez com movimento reduzido', () => {
    const { container } = render(<CountUp cents={123456} />)
    expect(container.querySelector('[aria-hidden]')?.textContent).toBe(formatBrl(123456))
  })

  it('conta de zero até o valor final quando há movimento', async () => {
    vi.stubGlobal('matchMedia', () => ({ matches: false, addEventListener: () => {}, removeEventListener: () => {} }))
    vi.useFakeTimers({ toFake: ['requestAnimationFrame', 'cancelAnimationFrame', 'performance'] })
    const { container } = render(<CountUp cents={123456} />)
    const visible = container.querySelector('[aria-hidden]')
    expect(visible?.textContent).toBe(formatBrl(0))
    expect(container.querySelector('.sr-only')?.textContent).toBe(formatBrl(123456))
    await act(async () => {
      await vi.advanceTimersByTimeAsync(1000)
    })
    expect(visible?.textContent).toBe(formatBrl(123456))
  })
})

describe('DonutChart', () => {
  it('desenha uma fatia por categoria com participação', () => {
    const { container } = render(
      <DonutChart
        slices={[
          { key: 'a', label: 'Moradia', basisPoints: 6000, color: '#5275D8' },
          { key: 'b', label: 'Lazer', basisPoints: 4000, color: '#A995E8' },
          { key: 'c', label: 'Vazia', basisPoints: 0, color: '#000000' },
        ]}
      />,
    )
    expect(container.querySelectorAll('circle')).toHaveLength(2)
  })

  it('mostra no centro a participação e o valor da fatia ativa', () => {
    const { container, getByText } = render(
      <DonutChart
        centerLabel="gastos no mês"
        centerDetail="R$ 100,00"
        slices={[
          { key: 'a', label: 'Moradia', basisPoints: 6000, color: '#5275D8', detail: 'R$ 60,00' },
          { key: 'b', label: 'Lazer', basisPoints: 4000, color: '#A995E8', detail: 'R$ 40,00' },
        ]}
      />,
    )
    expect(getByText('R$ 100,00')).toBeTruthy()
    fireEvent.mouseEnter(container.querySelectorAll('circle')[1])
    expect(getByText('Lazer')).toBeTruthy()
    expect(getByText('R$ 40,00')).toBeTruthy()
  })
})

const sizes = [
  ['offsetWidth', 800],
  ['offsetHeight', 288],
  ['clientWidth', 800],
  ['clientHeight', 288],
] as const

describe('MonthlyBarsChart', () => {
  beforeAll(() => {
    for (const [property, size] of sizes) Object.defineProperty(HTMLElement.prototype, property, { configurable: true, get: () => size })
  })

  afterAll(() => {
    for (const [property] of sizes) Reflect.deleteProperty(HTMLElement.prototype, property)
  })

  const points = [
    { key: '2027-01', label: 'jan 27', expensesCents: 10000, incomeCents: 15000, goalTransfersCents: 0, balanceCents: 5000 },
    { key: '2027-02', label: 'fev 27', expensesCents: 20000, incomeCents: 15000, goalTransfersCents: 0, balanceCents: -5000 },
  ]

  it('desenha as barras de despesas e receitas e a linha de saldo', () => {
    const { container } = render(<MonthlyBarsChart points={points} selected="2027-01" hasIncome />)
    expect(container.querySelectorAll('.recharts-bar-rectangle')).toHaveLength(4)
    expect(container.querySelector('.recharts-line')).toBeTruthy()
  })

  it('omite receitas e saldo quando o acompanhamento de receitas está desligado', () => {
    const { container } = render(<MonthlyBarsChart points={points} selected="2027-01" hasIncome={false} />)
    expect(container.querySelectorAll('.recharts-bar-rectangle')).toHaveLength(2)
    expect(container.querySelector('.recharts-line')).toBeNull()
  })
})
