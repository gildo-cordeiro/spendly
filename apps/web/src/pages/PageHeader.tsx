import type { ReactNode, Ref } from 'react'

type PageHeaderProps = {
  title: string
  eyebrow?: string
  description?: string
  actions?: ReactNode
  titleRef?: Ref<HTMLHeadingElement>
  /** `section` é o título de um bloco dentro de outra página: h2, menor. */
  level?: 'page' | 'section'
}

export function PageHeader({ title, eyebrow, description, actions, titleRef, level = 'page' }: PageHeaderProps) {
  const Heading = level === 'page' ? 'h1' : 'h2'
  return (
    <div className="flex flex-wrap items-end justify-between gap-4">
      <div className="flex flex-col gap-1">
        {eyebrow && <p className="text-xs font-semibold tracking-wider text-primary-strong uppercase">{eyebrow}</p>}
        <Heading
          ref={titleRef}
          className={level === 'page' ? 'text-2xl font-bold tracking-tight outline-none sm:text-3xl' : 'text-xl font-bold tracking-tight outline-none'}
          tabIndex={-1}
        >
          {title}
        </Heading>
        {description && <p className="text-sm text-muted-foreground">{description}</p>}
      </div>
      {actions}
    </div>
  )
}
