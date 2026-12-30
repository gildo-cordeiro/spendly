import { buttonVariants as shadcnButtonVariants } from '@/components/ui/button'
import { cn } from '@/lib/utils'

export const variantMap = { primary: 'default', secondary: 'outline', ghost: 'ghost', destructive: 'destructive' } as const

export const sizeClass = {
  default: 'h-11 rounded-xl px-5 font-semibold',
  sm: 'h-9 rounded-lg px-3 font-semibold',
} as const

type AppButtonVariants = {
  variant?: keyof typeof variantMap
  size?: 'default' | 'sm'
  className?: string
}

export function buttonVariants({ variant = 'primary', size = 'default', className }: AppButtonVariants = {}) {
  return shadcnButtonVariants({ variant: variantMap[variant], size, className: cn(sizeClass[size], className) })
}
