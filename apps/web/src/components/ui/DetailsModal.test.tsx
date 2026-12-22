import { fireEvent, render, screen } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'
import { DetailsModal } from './DetailsModal'

describe('DetailsModal', () => {
  it('mostra título, subtítulo e conteúdo', () => {
    render(
      <DetailsModal title="Parcelas" subtitle="Janeiro" onClose={vi.fn()}>
        <p>Conteúdo</p>
      </DetailsModal>,
    )
    expect(screen.getByRole('dialog', { name: 'Parcelas' })).toBeTruthy()
    expect(screen.getByText('Janeiro')).toBeTruthy()
    expect(screen.getByText('Conteúdo')).toBeTruthy()
  })

  it.each([
    ['botão Fechar', () => fireEvent.click(screen.getByRole('button', { name: 'Fechar' }))],
    ['Esc', () => fireEvent(screen.getByRole('dialog'), new Event('cancel', { cancelable: true }))],
    ['clique fora', () => fireEvent.click(screen.getByRole('dialog'))],
  ])('fecha com %s e devolve o foco a quem abriu', async (_name, close) => {
    const onClose = vi.fn()
    const trigger = document.createElement('button')
    document.body.append(trigger)
    trigger.focus()
    render(
      <DetailsModal title="Parcelas" onClose={onClose}>
        <p>Conteúdo</p>
      </DetailsModal>,
    )
    close()
    await vi.waitFor(() => expect(onClose).toHaveBeenCalledTimes(1))
    expect(document.activeElement).toBe(trigger)
    trigger.remove()
  })

  it('não fecha enquanto está ocupado', async () => {
    const onClose = vi.fn()
    render(
      <DetailsModal title="Parcelas" busy onClose={onClose}>
        <p>Conteúdo</p>
      </DetailsModal>,
    )
    fireEvent.click(screen.getByRole('button', { name: 'Fechar' }))
    fireEvent(screen.getByRole('dialog'), new Event('cancel', { cancelable: true }))
    await new Promise((resolve) => setTimeout(resolve, 250))
    expect(onClose).not.toHaveBeenCalled()
  })
})
