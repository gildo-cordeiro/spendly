import { describe, expect, it } from 'vitest'
import { colorFolder, coupleImage, coupleMoodPoses, defaultMascot, mascotImage, moodPoses } from './mascotCatalog'

describe('catálogo de mascotes', () => {
  it('monta o caminho da imagem por personagem, cor e pose', () => {
    expect(mascotImage({ character: 'MAX', color: '#F4C56E' }, 'triste')).toBe('/mascots/max/soft-yellow/triste.webp')
    expect(mascotImage(defaultMascot, 'feliz')).toBe('/mascots/penny/lilac/feliz.webp')
  })

  it('ignora maiúsculas no hex e cai em lilás para cor desconhecida', () => {
    expect(colorFolder('#ef858c')).toBe('coral')
    expect(colorFolder('#000000')).toBe('lilac')
  })

  it('cada humor tem uma pose, no casal também', () => {
    expect(moodPoses).toEqual({ VERY_HAPPY: 'comemorando', CALM: 'tranquilo', WORRIED: 'preocupado', SAD: 'triste' })
    expect(coupleImage(coupleMoodPoses.SAD)).toBe('/mascots/casal/preocupado.webp')
  })
})
