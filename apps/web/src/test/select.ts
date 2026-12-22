import { expect } from 'vitest'
import { fireEvent, screen, waitFor } from '@testing-library/react'

export async function chooseOption(trigger: HTMLElement, value: string) {
  fireEvent.keyDown(trigger, { key: 'Enter' })
  const option = await waitFor(() => {
    const found = document.querySelector<HTMLElement>(`[role="option"][data-value="${CSS.escape(value)}"]`)
    if (!found) throw new Error(`Opção ${value} não encontrada`)
    return found
  })
  fireEvent.pointerDown(option, { pointerType: 'mouse' })
  fireEvent.pointerUp(option, { pointerType: 'mouse' })
  await waitFor(() => expect(screen.queryByRole('listbox')).toBeNull())
}
