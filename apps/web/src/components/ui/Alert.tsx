import { CircleAlert, CircleCheck, Info } from 'lucide-react'
import type { HTMLAttributes } from 'react'
import { cn } from '../../lib/cn'

const tones = {
  info: { icon: Info, className: 'border-accent/40 bg-secondary text-foreground [&>svg]:text-primary' },
  success: { icon: CircleCheck, className: 'border-success/30 bg-success-soft text-success-text' },
  error: { icon: CircleAlert, className: 'border-destructive/30 bg-destructive-soft text-destructive-text' },
} as const

type AlertProps = HTMLAttributes<HTMLParagraphElement> & { tone?: keyof typeof tones }

/** Aviso em linha com ícone; o texto lido pelo leitor de tela é só o conteúdo. */
export function Alert({ tone = 'info', className, children, ...rest }: AlertProps) {
  const { icon: Icon, className: toneClass } = tones[tone]
  return (
    <p
      {...rest}
      className={cn(
        'flex animate-in items-start gap-2.5 rounded-xl border px-4 py-3 text-sm duration-300 fade-in slide-in-from-top-1',
        toneClass,
        className,
      )}
    >
      <Icon className="mt-px size-4 shrink-0" aria-hidden="true" />
      <span>{children}</span>
    </p>
  )
}
