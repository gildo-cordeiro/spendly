import { render, screen } from '@testing-library/react'
import { MemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { MascotGatewayContext } from '../../mascot/mascotGateway'
import { ProfileContext } from '../../profile/profileContext'
import { signedInSession } from '../../test/fakeAuth'
import { fakeMascotGateway, maxMint, moodOf } from '../../test/fakeMascot'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { MoodCard } from './MoodCard'

function renderCard(gateway = fakeMascotGateway(), profile: 'PERSONAL' | 'COUPLE' = 'PERSONAL') {
  render(
    <AuthProvider session={signedInSession()}>
      <MascotGatewayContext value={gateway}>
        <ProfileContext
          value={{
            profile,
            selected: profile,
            account: profile === 'COUPLE' ? coupleAccount : null,
            loaded: true,
            select: vi.fn(),
            reload: vi.fn(),
          }}
        >
          <MemoryRouter>
            <MoodCard month="2026-12" />
          </MemoryRouter>
        </ProfileContext>
      </MascotGatewayContext>
    </AuthProvider>,
  )
}

describe('humor do mês', () => {
  it('mostra o mascote escolhido na pose do humor e os motivos vindos da API', async () => {
    renderCard(
      fakeMascotGateway({
        mascot: vi.fn(async () => maxMint),
        mood: vi.fn(async () => moodOf('WORRIED', 'Vamos ficar de olho.')),
      }),
    )
    expect(await screen.findByText('Vamos ficar de olho.')).toBeTruthy()
    expect(screen.getByText('Você usou 40% do orçamento.')).toBeTruthy()
    const image = screen.getByRole('img', { name: 'Seu mascote, humor preocupado' })
    expect(image.getAttribute('src')).toBe('/mascots/max/mint/preocupado.webp')
  })

  it('sem escolha usa a Penny lilás', async () => {
    renderCard()
    const image = await screen.findByRole('img', { name: 'Seu mascote, humor tranquilo' })
    expect(image.getAttribute('src')).toBe('/mascots/penny/lilac/tranquilo.webp')
  })

  it('no perfil Casal mostra os dois mascotes juntos', async () => {
    renderCard(fakeMascotGateway({ mood: vi.fn(async () => moodOf('VERY_HAPPY', 'Mês ótimo!')) }), 'COUPLE')
    expect(await screen.findByText('Humor do casal')).toBeTruthy()
    const image = screen.getByRole('img', { name: 'Penny e Max, humor muito feliz' })
    expect(image.getAttribute('src')).toBe('/mascots/casal/comemorando.webp')
  })
})
