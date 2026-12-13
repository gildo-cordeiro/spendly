import { useSearchParams } from 'react-router'
import { type ReferenceMonth, currentReferenceMonth, isReferenceMonth } from '../lib/referenceMonth'

export const monthParam = 'mes'

/** Mês selecionado na URL (`?mes=2026-12`), para sobreviver a recarregar e compartilhar o link. */
export function useReferenceMonth(): [ReferenceMonth, (month: ReferenceMonth) => void] {
  const [params, setParams] = useSearchParams()
  const fromUrl = params.get(monthParam)
  const month = fromUrl !== null && isReferenceMonth(fromUrl) ? fromUrl : currentReferenceMonth()
  const setMonth = (next: ReferenceMonth) => {
    setParams((current) => {
      const updated = new URLSearchParams(current)
      updated.set(monthParam, next)
      return updated
    })
  }
  return [month, setMonth]
}
