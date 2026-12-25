import { fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { applyTheme, themeStorageKey } from '../../theme/theme'
import { AppearanceCard } from './AppearanceCard'

afterEach(() => {
  localStorage.clear()
  document.documentElement.classList.remove('dark')
})

describe('applyTheme', () => {
  it('em Automático segue o sistema', () => {
    vi.stubGlobal('matchMedia', () => ({ matches: true }))
    applyTheme('system')
    expect(document.documentElement.classList.contains('dark')).toBe(true)
    vi.unstubAllGlobals()
  })
})

describe('AppearanceCard', () => {
  it('começa em Automático quando nada foi escolhido', () => {
    render(<AppearanceCard />)
    expect((screen.getByRole('radio', { name: /Automático/ }) as HTMLInputElement).checked).toBe(true)
  })

  it('aplica e guarda o tema escuro', () => {
    render(<AppearanceCard />)
    fireEvent.click(screen.getByRole('radio', { name: /Escuro/ }))
    expect(document.documentElement.classList.contains('dark')).toBe(true)
    expect(localStorage.getItem(themeStorageKey)).toBe('dark')
  })

  it('volta ao claro e ao automático', () => {
    localStorage.setItem(themeStorageKey, 'dark')
    render(<AppearanceCard />)
    expect((screen.getByRole('radio', { name: /Escuro/ }) as HTMLInputElement).checked).toBe(true)
    fireEvent.click(screen.getByRole('radio', { name: /Claro/ }))
    expect(document.documentElement.classList.contains('dark')).toBe(false)
    fireEvent.click(screen.getByRole('radio', { name: /Automático/ }))
    expect(localStorage.getItem(themeStorageKey)).toBeNull()
  })
})
