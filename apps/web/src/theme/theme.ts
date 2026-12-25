export type ThemeChoice = 'system' | 'light' | 'dark'

export const themeStorageKey = 'spendly.theme'

const darkQuery = '(prefers-color-scheme: dark)'

export function readThemeChoice(): ThemeChoice {
  try {
    const stored = localStorage.getItem(themeStorageKey)
    return stored === 'light' || stored === 'dark' ? stored : 'system'
  } catch {
    return 'system'
  }
}

export function applyTheme(choice: ThemeChoice) {
  const dark = choice === 'dark' || (choice === 'system' && matchMedia(darkQuery).matches)
  document.documentElement.classList.toggle('dark', dark)
}

export function saveThemeChoice(choice: ThemeChoice) {
  try {
    if (choice === 'system') localStorage.removeItem(themeStorageKey)
    else localStorage.setItem(themeStorageKey, choice)
  } catch {
    // Sem armazenamento a escolha vale só até recarregar a página.
  }
  applyTheme(choice)
}

export function followSystemTheme() {
  const query = matchMedia(darkQuery)
  const update = () => {
    if (readThemeChoice() === 'system') applyTheme('system')
  }
  query.addEventListener('change', update)
  return () => query.removeEventListener('change', update)
}
