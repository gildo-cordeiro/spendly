import { useEffect, useRef, useState } from 'react'
import { NavLink, Outlet, useLocation, useSearchParams } from 'react-router'
import { MonthPicker } from '../components/ui'
import { isReferenceMonth } from '../lib/referenceMonth'
import styles from './AppLayout.module.css'
import { navItems } from './navigation'
import { UserMenu } from './UserMenu'
import { monthParam, useReferenceMonth } from './useReferenceMonth'

export function AppLayout() {
  const [month, setMonth] = useReferenceMonth()
  const [params] = useSearchParams()
  const location = useLocation()
  const [menuOpen, setMenuOpen] = useState(false)
  const [lastPathname, setLastPathname] = useState(location.pathname)
  const menuButtonRef = useRef<HTMLButtonElement>(null)
  const firstLinkRef = useRef<HTMLAnchorElement>(null)

  if (lastPathname !== location.pathname) {
    setLastPathname(location.pathname)
    setMenuOpen(false)
  }

  useEffect(() => {
    if (!menuOpen) return
    firstLinkRef.current?.focus()
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setMenuOpen(false)
        menuButtonRef.current?.focus()
      }
    }
    document.addEventListener('keydown', closeOnEscape)
    return () => document.removeEventListener('keydown', closeOnEscape)
  }, [menuOpen])

  const monthInUrl = isReferenceMonth(params.get(monthParam) ?? '')
  const search = monthInUrl ? `?${new URLSearchParams({ [monthParam]: month })}` : ''

  return (
    <div className={styles.shell}>
      <a className={styles.skipLink} href="#conteudo">
        Pular para o conteúdo
      </a>
      <aside id="menu-principal" className={[styles.sidebar, menuOpen && styles.sidebarOpen].filter(Boolean).join(' ')}>
        <NavLink to={{ pathname: '/', search }} className={styles.brand}>
          Spendly
        </NavLink>
        <nav className={styles.nav} aria-label="Principal">
          <ul>
            {navItems.map((item, index) => (
              <li key={item.path}>
                <NavLink
                  ref={index === 0 ? firstLinkRef : undefined}
                  to={{ pathname: item.path, search }}
                  end={item.path === '/'}
                  className={({ isActive }) => [styles.link, isActive && styles.active].filter(Boolean).join(' ')}
                >
                  {item.label}
                </NavLink>
              </li>
            ))}
          </ul>
        </nav>
      </aside>
      {menuOpen && <div className={styles.backdrop} aria-hidden="true" onClick={() => setMenuOpen(false)} />}
      <div className={styles.main} inert={menuOpen}>
        <header className={styles.header}>
          <button
            ref={menuButtonRef}
            type="button"
            className={styles.menuButton}
            aria-expanded={menuOpen}
            aria-controls="menu-principal"
            onClick={() => setMenuOpen((open) => !open)}
          >
            {menuOpen ? 'Fechar menu' : 'Menu'}
          </button>
          <span className={styles.headerBrand} aria-hidden="true">
            Spendly
          </span>
          <MonthPicker value={month} onChange={setMonth} />
          <UserMenu />
        </header>
        <main id="conteudo" className={styles.content} tabIndex={-1}>
          <Outlet />
        </main>
      </div>
    </div>
  )
}
