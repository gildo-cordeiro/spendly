import { cn } from '../../lib/utils'
import { categoryBackground, categoryIcon, hasCategoryColor } from './categoryAppearance'

type CategoryBadgeProps = {
  icon: string
  color: string
  size?: 'default' | 'lg'
  className?: string
}

export function CategoryBadge({ icon, color, size = 'default', className }: CategoryBadgeProps) {
  const Icon = categoryIcon(icon).icon
  return (
    <span
      className={cn(
        'grid shrink-0 place-items-center rounded-xl text-primary-foreground shadow-xs transition-colors duration-200',
        size === 'lg' ? 'size-14 rounded-2xl [&_svg]:size-7' : 'size-10 [&_svg]:size-5',
        !hasCategoryColor(color) && 'bg-linear-to-br from-primary to-lilac',
        className,
      )}
      style={categoryBackground(color)}
      aria-hidden="true"
    >
      <Icon />
    </span>
  )
}
