import { Wallet } from 'lucide-react'
import { cn } from '../../lib/cn'

/** Marca do Spendly: ícone em degradê azul para lilás seguido do nome. */
export function BrandMark({ className, compact = false }: { className?: string; compact?: boolean }) {
  return (
    <span className={cn('inline-flex items-center gap-2.5', className)}>
      <span
        className={cn(
          'grid place-items-center rounded-xl bg-linear-to-br from-primary to-accent text-primary-foreground shadow-md shadow-primary/30',
          compact ? 'size-8' : 'size-9',
        )}
        aria-hidden="true"
      >
        <Wallet className={compact ? 'size-4' : 'size-[18px]'} />
      </span>
      <span className={cn('font-bold tracking-tight text-foreground', compact ? 'text-base' : 'text-lg')}>Spendly</span>
    </span>
  )
}
