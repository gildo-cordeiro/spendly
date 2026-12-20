import type { MascotPreference, Mood } from '@spendly/api-client'
import { vi } from 'vitest'
import type { MascotGateway } from '../mascot/mascotGateway'

export function moodOf(mood: Mood['mood'] = 'CALM', message = 'Tudo sob controle.'): Mood {
  return {
    month: '2026-12',
    mood,
    message,
    reasons: [{ code: 'ON_TRACK', message: 'Você usou 40% do orçamento.', usedBasisPoints: 4000 }],
    criteria: { nearLimitBasisPoints: 8000, healthyBasisPoints: 5000, goalToleranceBasisPoints: 2000 },
  }
}

export function fakeMascotGateway(overrides: Partial<MascotGateway> = {}): MascotGateway {
  return {
    mascot: vi.fn(async () => null),
    setMascot: vi.fn(async (mascot) => mascot),
    mood: vi.fn(async () => moodOf()),
    ...overrides,
  }
}

export const maxMint: MascotPreference = { character: 'MAX', color: '#70C6A5' }
export const maxBlue: MascotPreference = { character: 'MAX', color: '#5487CC' }
