import { LoaderCircle } from 'lucide-react'
import type { ComponentProps, ReactNode } from 'react'
import { Button as ShadcnButton } from '@/components/ui/button'
import { cn } from '@/lib/utils'
import { sizeClass, variantMap } from './buttonVariants'

type ButtonProps = Omit<ComponentProps<'button'>, 'ref'> & {
  variant?: keyof typeof variantMap
  size?: 'default' | 'sm'
  loading?: boolean
  fullWidth?: boolean
  icon?: ReactNode
  ref?: ComponentProps<'button'>['ref']
}

/** Botão de ação. Enquanto `loading` for verdadeiro fica desabilitado, para evitar envio duplicado. */
export function Button({
  variant = 'primary',
  size = 'default',
  loading = false,
  fullWidth = false,
  icon,
  type = 'button',
  disabled,
  className,
  children,
  ...rest
}: ButtonProps) {
  return (
    <ShadcnButton
      {...rest}
      type={type}
      variant={variantMap[variant]}
      size={size}
      className={cn(sizeClass[size], fullWidth && 'w-full', className)}
      disabled={disabled || loading}
      aria-busy={loading || undefined}
    >
      {loading ? <LoaderCircle className="animate-spin" aria-hidden="true" /> : icon}
      {children}
    </ShadcnButton>
  )
}
