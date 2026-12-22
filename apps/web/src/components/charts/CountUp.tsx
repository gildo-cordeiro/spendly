import { useLayoutEffect, useRef } from 'react'
import { formatBrl } from '../../lib/money'

const duration = 900

function prefersMotion() {
  return typeof matchMedia === 'function' && !matchMedia('(prefers-reduced-motion: reduce)').matches
}

export function CountUp({ cents, className }: { cents: number; className?: string }) {
  const ref = useRef<HTMLSpanElement>(null)

  useLayoutEffect(() => {
    const element = ref.current
    if (!element || !prefersMotion() || typeof requestAnimationFrame !== 'function') return
    const start = performance.now()
    let frame = 0
    const step = (now: number) => {
      const progress = Math.min((now - start) / duration, 1)
      const eased = 1 - (1 - progress) ** 3
      element.textContent = formatBrl(Math.round(cents * eased))
      if (progress < 1) frame = requestAnimationFrame(step)
    }
    element.textContent = formatBrl(0)
    frame = requestAnimationFrame(step)
    return () => cancelAnimationFrame(frame)
  }, [cents])

  return (
    <span className={className}>
      <span className="sr-only">{formatBrl(cents)}</span>
      <span ref={ref} aria-hidden="true">
        {formatBrl(cents)}
      </span>
    </span>
  )
}
