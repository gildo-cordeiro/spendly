import { CalendarClock, CreditCard, HandCoins, LayoutDashboard, type LucideIcon, PiggyBank, Settings, TableProperties, Tags, Target, Users } from 'lucide-react'

export type NavItem = { path: string; label: string; icon: LucideIcon; coupleOnly?: boolean }

export const navItems: NavItem[] = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/planilha', label: 'Planilha', icon: TableProperties },
  { path: '/categorias', label: 'Categorias', icon: Tags },
  { path: '/cartoes', label: 'Cartões', icon: CreditCard },
  { path: '/parcelas', label: 'Compromissos', icon: CalendarClock },
  { path: '/planejamento', label: 'Planejamento', icon: Target },
  { path: '/metas', label: 'Metas', icon: PiggyBank },
  { path: '/conta-compartilhada', label: 'Conta compartilhada', icon: Users },
  { path: '/acerto-de-contas', label: 'Acerto de contas', icon: HandCoins, coupleOnly: true },
  { path: '/configuracoes', label: 'Configurações', icon: Settings },
]
