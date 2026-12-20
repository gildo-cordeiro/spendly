import { LayoutDashboard, type LucideIcon, PiggyBank, Repeat, Settings, TableProperties, Tags, Target, Users } from 'lucide-react'

export type NavItem = { path: string; label: string; icon: LucideIcon }

export const navItems: NavItem[] = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/planilha', label: 'Planilha', icon: TableProperties },
  { path: '/categorias', label: 'Categorias', icon: Tags },
  { path: '/planejamento', label: 'Planejamento', icon: Target },
  { path: '/metas', label: 'Metas', icon: PiggyBank },
  { path: '/despesas-fixas', label: 'Despesas fixas', icon: Repeat },
  { path: '/conta-compartilhada', label: 'Conta compartilhada', icon: Users },
  { path: '/configuracoes', label: 'Configurações', icon: Settings },
]
