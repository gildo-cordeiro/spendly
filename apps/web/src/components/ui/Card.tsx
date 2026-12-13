import { type HTMLAttributes, useId } from 'react'
import styles from './Card.module.css'

type CardProps = HTMLAttributes<HTMLElement> & {
  heading?: string
}

/** Cartão branco com borda suave, sem sombra. Com `heading`, vira uma seção rotulada. */
export function Card({ heading, className, children, ...rest }: CardProps) {
  const headingId = useId()
  const classes = [styles.card, className].filter(Boolean).join(' ')
  if (!heading) {
    return (
      <div {...rest} className={classes}>
        {children}
      </div>
    )
  }
  return (
    <section {...rest} className={classes} aria-labelledby={headingId}>
      <h2 id={headingId} className={styles.title}>
        {heading}
      </h2>
      {children}
    </section>
  )
}
