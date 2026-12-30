import { buttonVariants as shadcnButtonVariants } from '@/components/ui/button'

const variantMap = { primary: 'default', secondary: 'outline', ghost: 'ghost', destructive: 'destructive' } as const

type AppButtonVariants = {
  variant?: keyof typeof variantMap
  size?: 'default' | 'sm'
  className?: string
}

export function buttonVariants({ variant = 'primary', size = 'default', className }: AppButtonVariants = {}) {
  return shadcnButtonVariants({ variant: variantMap[variant], size, className })
}
