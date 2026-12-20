import type { Category } from '@spendly/api-client'
import {
  Baby,
  BookOpen,
  Briefcase,
  Bus,
  Car,
  Clapperboard,
  Coffee,
  CreditCard,
  Droplet,
  Dumbbell,
  Fuel,
  Gamepad2,
  Gift,
  GraduationCap,
  HandHeart,
  Headphones,
  House,
  Landmark,
  type LucideIcon,
  PawPrint,
  PiggyBank,
  Pill,
  Plane,
  Receipt,
  Shapes,
  Shirt,
  ShoppingBag,
  ShoppingCart,
  Smartphone,
  Stethoscope,
  TrendingUp,
  Tv,
  Utensils,
  Wifi,
  Wine,
  Wrench,
  Zap,
} from 'lucide-react'
import type { CSSProperties } from 'react'

export type BudgetGroup = Category['budgetGroup']

export const budgetGroups: BudgetGroup[] = ['NEEDS', 'WANTS', 'SAVINGS', 'UNCLASSIFIED']

export const budgetGroupLabels: Record<BudgetGroup, string> = {
  NEEDS: 'Necessidades',
  WANTS: 'Desejos',
  SAVINGS: 'Poupança e investimentos',
  UNCLASSIFIED: 'Sem classificação',
}

type CategoryIcon = { icon: LucideIcon; label: string }

// A API guarda o nome do Material Symbols (o app mobile desenha esses ícones); aqui cada nome
// ganha o equivalente mais próximo do lucide.
const categoryIcons: Record<string, CategoryIcon> = {
  home: { icon: House, label: 'Casa' },
  shopping_cart: { icon: ShoppingCart, label: 'Carrinho de compras' },
  directions_car: { icon: Car, label: 'Carro' },
  medical_services: { icon: Stethoscope, label: 'Saúde' },
  school: { icon: GraduationCap, label: 'Escola' },
  sports_esports: { icon: Gamepad2, label: 'Videogame' },
  restaurant: { icon: Utensils, label: 'Restaurante' },
  shopping_bag: { icon: ShoppingBag, label: 'Sacola de compras' },
  subscriptions: { icon: Tv, label: 'Assinaturas' },
  flight: { icon: Plane, label: 'Avião' },
  savings: { icon: PiggyBank, label: 'Cofrinho' },
  trending_up: { icon: TrendingUp, label: 'Gráfico em alta' },
  pets: { icon: PawPrint, label: 'Pets' },
  fitness_center: { icon: Dumbbell, label: 'Academia' },
  receipt_long: { icon: Receipt, label: 'Conta a pagar' },
  card_giftcard: { icon: Gift, label: 'Presente' },
  category: { icon: Shapes, label: 'Categoria' },
  bolt: { icon: Zap, label: 'Energia' },
  water_drop: { icon: Droplet, label: 'Água' },
  wifi: { icon: Wifi, label: 'Internet' },
  phone_iphone: { icon: Smartphone, label: 'Celular' },
  local_gas_station: { icon: Fuel, label: 'Combustível' },
  directions_bus: { icon: Bus, label: 'Ônibus' },
  local_pharmacy: { icon: Pill, label: 'Farmácia' },
  child_care: { icon: Baby, label: 'Filhos' },
  checkroom: { icon: Shirt, label: 'Roupas' },
  local_cafe: { icon: Coffee, label: 'Café' },
  local_bar: { icon: Wine, label: 'Bar' },
  movie: { icon: Clapperboard, label: 'Cinema' },
  music_note: { icon: Headphones, label: 'Música' },
  menu_book: { icon: BookOpen, label: 'Livros' },
  build: { icon: Wrench, label: 'Manutenção' },
  volunteer_activism: { icon: HandHeart, label: 'Doações' },
  account_balance: { icon: Landmark, label: 'Banco' },
  credit_card: { icon: CreditCard, label: 'Cartão de crédito' },
  work: { icon: Briefcase, label: 'Trabalho' },
}

export const defaultCategoryIcon = 'category'

export const categoryIconNames = Object.keys(categoryIcons)

export function categoryIcon(name: string): CategoryIcon {
  return categoryIcons[name] ?? { icon: Shapes, label: name }
}

// São dados enviados à API (#RRGGBB), não tokens da marca: as cores das categorias iniciais.
export const categoryColorOptions = [
  { value: '#5275D8', label: 'Azul' },
  { value: '#2E9E6B', label: 'Verde' },
  { value: '#3A8FB7', label: 'Azul-claro' },
  { value: '#D9534F', label: 'Vermelho' },
  { value: '#6C5CE7', label: 'Roxo' },
  { value: '#A995E8', label: 'Lilás' },
  { value: '#E67E22', label: 'Laranja' },
  { value: '#D46BA3', label: 'Rosa' },
  { value: '#8E6CC9', label: 'Violeta' },
  { value: '#1FA2A6', label: 'Turquesa' },
  { value: '#C9A227', label: 'Mostarda' },
  { value: '#4CAF50', label: 'Verde-claro' },
  { value: '#7A8199', label: 'Cinza' },
] as const

const hexColor = /^#[0-9a-f]{6}$/i

export function hasCategoryColor(color: string): boolean {
  return hexColor.test(color)
}

export function categoryBackground(color: string): CSSProperties | undefined {
  return hasCategoryColor(color) ? { backgroundColor: color } : undefined
}
