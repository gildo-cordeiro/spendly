import { render, screen } from '@testing-library/react'
import { MemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../auth/AuthProvider'
import { ProfileContext } from '../profile/profileContext'
import { signedInSession } from '../test/fakeAuth'
import { fakeMascotGateway, maxMint } from '../test/fakeMascot'
import { coupleAccount } from '../test/fakeSharedAccount'
import { Companion } from './Companion'
import { MascotGatewayContext } from './mascotGateway'

function renderCompanion(gateway = fakeMascotGateway(), profile: 'PERSONAL' | 'COUPLE' = 'PERSONAL', decorative = false) {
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
            <Companion pose="moeda" couplePose="meta" decorative={decorative} />
          </MemoryRouter>
        </ProfileContext>
      </MascotGatewayContext>
    </AuthProvider>,
  )
}

describe('companheiro', () => {
  it('usa o mascote escolhido na pose pedida', async () => {
    renderCompanion(fakeMascotGateway({ mascot: vi.fn(async () => maxMint) }))
    expect((await screen.findByAltText('Seu mascote')).getAttribute('src')).toBe('/mascots/max/mint/moeda.webp')
  })

  it('sem escolha ou com falha ao carregar usa a Penny lilás', async () => {
    renderCompanion(fakeMascotGateway({ mascot: vi.fn(async () => Promise.reject(new Error('fora do ar'))) }))
    expect((await screen.findByAltText('Seu mascote')).getAttribute('src')).toBe('/mascots/penny/lilac/moeda.webp')
  })

  it('no perfil Casal mostra a dupla sem pedir a preferência', async () => {
    const gateway = fakeMascotGateway()
    renderCompanion(gateway, 'COUPLE')
    expect((await screen.findByAltText('Penny e Max')).getAttribute('src')).toBe('/mascots/casal/meta.webp')
    expect(gateway.mascot).not.toHaveBeenCalled()
  })

  it('decorativo não tem texto alternativo', async () => {
    renderCompanion(fakeMascotGateway(), 'PERSONAL', true)
    expect(await screen.findByRole('presentation')).toBeTruthy()
  })
})
