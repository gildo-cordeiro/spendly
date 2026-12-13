import type { ReactNode } from 'react'
import styles from './Field.module.css'

type FieldProps = {
  id: string
  label: string
  error?: string
  hint?: string
  prefix?: string
  children: ReactNode
}

/** Moldura comum dos campos: rótulo, contorno, prefixo, dica e erro ligados por id. */
export function Field({ id, label, error, hint, prefix, children }: FieldProps) {
  return (
    <div className={styles.field}>
      <label className={styles.label} htmlFor={id}>
        {label}
      </label>
      <div className={[styles.control, error && styles.invalid].filter(Boolean).join(' ')}>
        {prefix && (
          <span className={styles.prefix} aria-hidden="true">
            {prefix}
          </span>
        )}
        {children}
      </div>
      {hint && !error && (
        <span id={`${id}-hint`} className={styles.hint}>
          {hint}
        </span>
      )}
      {error && (
        <span id={`${id}-error`} className={styles.error}>
          {error}
        </span>
      )}
    </div>
  )
}
