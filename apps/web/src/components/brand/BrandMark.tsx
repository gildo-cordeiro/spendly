import { cn } from '../../lib/utils'
import { BrandIcon } from './BrandIcon'

export function BrandMark({ className, compact = false }: { className?: string; compact?: boolean }) {
  return (
    <span className={cn('inline-flex items-center gap-2.5', className)}>
      <BrandIcon className={compact ? 'size-8' : 'size-9'} />
      <span className={cn('font-display font-bold tracking-tight text-foreground', compact ? 'text-base' : 'text-lg')}>
        spendly
      </span>
    </span>
  )
}
