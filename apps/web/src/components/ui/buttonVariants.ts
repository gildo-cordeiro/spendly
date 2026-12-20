import { cva } from 'class-variance-authority'

export const buttonVariants = cva(
  [
    'inline-flex shrink-0 cursor-pointer items-center justify-center gap-2 whitespace-nowrap rounded-xl text-sm font-semibold',
    'transition-all duration-200 ease-out outline-none select-none active:scale-[0.98]',
    'focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background',
    'disabled:pointer-events-none disabled:opacity-50 [&_svg]:size-4 [&_svg]:shrink-0',
  ],
  {
    variants: {
      variant: {
        primary:
          'bg-primary text-primary-foreground shadow-md shadow-primary/25 hover:-translate-y-px hover:bg-primary-strong hover:shadow-lg hover:shadow-primary/30',
        secondary: 'border border-border bg-card text-foreground shadow-xs hover:border-accent/70 hover:bg-secondary',
        ghost: 'text-muted-foreground hover:bg-secondary hover:text-foreground',
        destructive:
          'bg-destructive-text text-primary-foreground shadow-md shadow-destructive/25 hover:-translate-y-px hover:bg-destructive-text/90',
      },
      size: {
        default: 'h-11 px-5',
        sm: 'h-9 rounded-lg px-3',
      },
    },
    defaultVariants: { variant: 'primary', size: 'default' },
  },
)
