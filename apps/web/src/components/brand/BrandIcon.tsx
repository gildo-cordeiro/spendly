import { cn } from '../../lib/cn'

export function BrandIcon({ className, tile = true }: { className?: string; tile?: boolean }) {
  return (
    <svg viewBox="0 0 512 512" fill="none" className={cn('shrink-0', className)} aria-hidden="true">
      {tile && <rect width="512" height="512" rx="116" className="fill-primary" />}
      <path
        d="M256 62V108M256 404V450"
        className="stroke-primary-foreground"
        strokeWidth="30"
        strokeLinecap="round"
      />
      <path d="M326 186A70 70 0 1 0 256 256" className="stroke-accent" strokeWidth="46" strokeLinecap="round" />
      <path
        d="M256 256A70 70 0 1 1 186 326"
        className="stroke-primary-foreground"
        strokeWidth="46"
        strokeLinecap="round"
      />
    </svg>
  )
}
