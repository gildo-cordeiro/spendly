import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileProvider } from '../../profile/ProfileProvider'
import { ProfileSwitch } from '../../profile/ProfileSwitch'
import { signedInSession } from '../../test/fakeAuth'
import { coupleAccount, fakeSharedAccountGateway, pendingInvitation, soloAccount } from '../../test/fakeSharedAccount'
import { AcceptInvitationPage } from './AcceptInvitationPage'
import { SharedAccountPage } from './SharedAccountPage'
import { SharedAccountGatewayContext } from './sharedAccountGateway'

function renderAt(path: string, gateway = fakeSharedAccountGateway()) {
  sessionStorage.clear()
  const router = createMemoryRouter(
    [
      {
        path: '/',
        element: (
          <>
            <ProfileSwitch />
            <p>Início</p>
          </>
        ),
      },
      { path: '/conta-compartilhada', element: <SharedAccountPage /> },
      { path: '/convite', element: <AcceptInvitationPage /> },
    ],
    { initialEntries: [path] },
  )
  render(
    <AuthProvider session={signedInSession()}>
      <SharedAccountGatewayContext value={gateway}>
        <ProfileProvider>
          <RouterProvider router={router} />
        </ProfileProvider>
      </SharedAccountGatewayContext>
    </AuthProvider>,
  )
  return { gateway, router }
}

describe('seletor de perfil', () => {
  it('mostra Pessoal selecionado e os nomes do casal', async () => {
    renderAt('/', fakeSharedAccountGateway({ account: async () => coupleAccount }))
    const casal = await screen.findByRole('button', { name: /Casal/ })
    expect(casal.textContent).toContain('Gildo e Alex')
    expect(screen.getByRole('button', { name: /Pessoal/ }).getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(casal)
    expect(casal.getAttribute('aria-pressed')).toBe('true')
    expect(sessionStorage.getItem('spendly.profile')).toBe('COUPLE')
  })
})

describe('conta compartilhada', () => {
  it('convida por e-mail e valida o formato', async () => {
    const { gateway } = renderAt('/conta-compartilhada')
    fireEvent.click(await screen.findByRole('button', { name: 'Convidar por e-mail' }))
    const field = await screen.findByLabelText('E-mail de quem vai entrar')
    fireEvent.change(field, { target: { value: 'invalido' } })
    fireEvent.click(screen.getByRole('button', { name: 'Enviar convite' }))
    expect(await screen.findByText('Informe um e-mail válido.')).toBeTruthy()
    expect(gateway.invite).not.toHaveBeenCalled()

    fireEvent.change(field, { target: { value: 'alex@example.com' } })
    fireEvent.click(screen.getByRole('button', { name: 'Enviar convite' }))
    await waitFor(() => expect(gateway.invite).toHaveBeenCalledWith('alex@example.com'))
    expect(await screen.findByText('Convite enviado.')).toBeTruthy()
  })

  it('lista pessoas e convites pendentes e permite cancelar', async () => {
    const gateway = fakeSharedAccountGateway({
      account: async () => soloAccount,
      invitations: async () => [pendingInvitation()],
    })
    renderAt('/conta-compartilhada', gateway)
    expect(await screen.findByText('alex@example.com')).toBeTruthy()
    expect(screen.getByText('Gildo Cordeiro')).toBeTruthy()
    expect(screen.queryByLabelText('E-mail de quem vai entrar')).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'Cancelar convite' }))
    await waitFor(() => expect(gateway.cancelInvitation).toHaveBeenCalledWith('inv-1'))
  })

  it('esconde o convite quando o casal está completo e sai com confirmação', async () => {
    const gateway = fakeSharedAccountGateway({ account: async () => coupleAccount })
    renderAt('/conta-compartilhada', gateway)
    await screen.findByText('Alex Souza')
    expect(screen.queryByLabelText('E-mail de quem vai entrar')).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'Sair do casal' }))
    expect(gateway.leave).not.toHaveBeenCalled()
    const dialog = screen.getByRole('alertdialog', { name: 'Confirmar saída do casal' })
    fireEvent.click(within(dialog).getByRole('button', { name: 'Sair do casal' }))
    await waitFor(() => expect(gateway.leave).toHaveBeenCalled())
  })
})

describe('aceitar convite', () => {
  it('lê o código do link colado, mostra o convite e aceita', async () => {
    const { gateway, router } = renderAt('/convite')
    fireEvent.change(await screen.findByLabelText('Link ou código do convite'), {
      target: { value: 'https://app.example/convite?token=abc123' },
    })
    fireEvent.click(screen.getByRole('button', { name: 'Ver convite' }))
    expect(await screen.findByText('Gildo Cordeiro convidou você para o perfil do casal')).toBeTruthy()
    expect(gateway.inspectInvitation).toHaveBeenCalledWith('abc123')
    fireEvent.click(screen.getByRole('button', { name: 'Aceitar convite' }))
    await waitFor(() => expect(gateway.acceptInvitation).toHaveBeenCalledWith('abc123'))
    await waitFor(() => expect(router.state.location.pathname).toBe('/'))
  })

  it('recusa o convite', async () => {
    const { gateway } = renderAt('/convite?token=xyz')
    fireEvent.click(await screen.findByRole('button', { name: 'Ver convite' }))
    fireEvent.click(await screen.findByRole('button', { name: 'Agora não' }))
    await waitFor(() => expect(gateway.declineInvitation).toHaveBeenCalledWith('xyz'))
  })
})
