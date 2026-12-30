import { CircleAlert, CircleCheck, Info } from 'lucide-react'
import type { ComponentProps } from 'react'
import { Alert as ShadcnAlert, AlertDescription } from '@/components/ui/alert'
import { cn } from '@/lib/utils'

const tones = {
  info: { icon: Info, className: '[&>svg]:text-primary' },
  success: { icon: CircleCheck, className: 'border-success/30 bg-success-soft text-success-text' },
  error: { icon: CircleAlert, className: 'border-destructive/30 bg-destructive-soft text-destructive-text' },
} as const

type AlertProps = Omit<ComponentProps<'div'>, 'ref'> & { tone?: keyof typeof tones }

/** Aviso em linha com ícone; o texto lido pelo leitor de tela é só o conteúdo. */
export function Alert({ tone = 'info', className, children, role, ...rest }: AlertProps) {
  const { icon: Icon, className: toneClass } = tones[tone]
  return (
    <ShadcnAlert role={role} {...rest} className={cn('animate-in duration-300 fade-in slide-in-from-top-1', toneClass, className)}>
      <Icon aria-hidden="true" />
      <AlertDescription className="text-inherit">{children}</AlertDescription>
    </ShadcnAlert>
  )
}
