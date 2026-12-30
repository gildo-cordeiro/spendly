import { cn } from '../lib/utils'

type MascotImageProps = {
  src: string
  alt: string
  className?: string
  animated?: boolean
}

export function MascotImage({ src, alt, className, animated = true }: MascotImageProps) {
  return <img src={src} alt={alt} draggable={false} className={cn('object-contain', animated && 'mascot-breathe', className)} />
}
