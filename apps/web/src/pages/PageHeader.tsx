import type { ReactNode, Ref } from 'react'

type PageHeaderProps = {
  title: string
  eyebrow?: string
  description?: string
  actions?: ReactNode
  titleRef?: Ref<HTMLHeadingElement>
}

export function PageHeader({ title, eyebrow, description, actions, titleRef }: PageHeaderProps) {
  return (
    <div className="flex flex-wrap items-end justify-between gap-4">
      <div className="flex flex-col gap-1">
        {eyebrow && <p className="text-xs font-semibold tracking-wider text-primary-strong uppercase">{eyebrow}</p>}
        <h1 ref={titleRef} className="text-2xl font-bold tracking-tight outline-none sm:text-3xl" tabIndex={-1}>
          {title}
        </h1>
        {description && <p className="text-sm text-muted-foreground">{description}</p>}
      </div>
      {actions}
    </div>
  )
}
