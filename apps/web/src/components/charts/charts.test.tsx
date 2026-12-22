import { act, render } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { formatBrl } from '../../lib/money'
import { CountUp } from './CountUp'
import { DonutChart } from './DonutChart'
import { TrendLine } from './TrendLine'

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
})

describe('TrendLine', () => {
  it('desenha um ponto por mês e não renderiza com menos de dois', () => {
    const points = [
      { key: '1', label: 'jan', value: 100, display: 'R$ 1,00' },
      { key: '2', label: 'fev', value: -50, display: '-R$ 0,50' },
    ]
    const { container, rerender } = render(<TrendLine points={points} />)
    expect(container.querySelectorAll('circle')).toHaveLength(2)
    rerender(<TrendLine points={points.slice(0, 1)} />)
    expect(container.querySelectorAll('svg')).toHaveLength(0)
  })
})
