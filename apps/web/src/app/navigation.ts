import { CreditCard, LayoutDashboard, type LucideIcon, PiggyBank, Settings, TableProperties, Tags, Target, Users } from 'lucide-react'

export type NavItem = { path: string; label: string; icon: LucideIcon }

export const navItems: NavItem[] = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/planilha', label: 'Planilha', icon: TableProperties },
  { path: '/categorias', label: 'Categorias', icon: Tags },
  { path: '/cartoes', label: 'Cartões', icon: CreditCard },
  { path: '/planejamento', label: 'Planejamento', icon: Target },
  { path: '/metas', label: 'Metas', icon: PiggyBank },
  { path: '/conta-compartilhada', label: 'Conta compartilhada', icon: Users },
  { path: '/configuracoes', label: 'Configurações', icon: Settings },
]
