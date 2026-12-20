import { cn } from '../../lib/cn'

export function BrandIcon({ className }: { className?: string }) {
  return <img src="/brand/logo-s.png" alt="" decoding="async" className={cn('shrink-0 object-contain', className)} />
}
