import { useEffect } from 'react'
import { Card } from '../components/ui'
import styles from './PlaceholderPage.module.css'

type PlaceholderPageProps = {
  title: string
  description: string
}

/** Tela ainda sem conteúdo: título, descrição e aviso de que a funcionalidade vem depois. */
export function PlaceholderPage({ title, description }: PlaceholderPageProps) {
  useEffect(() => {
    document.title = `${title} · Spendly`
  }, [title])

  return (
    <div className={styles.page}>
      <h1 className={styles.title}>{title}</h1>
      <Card>
        <p className={styles.description}>{description}</p>
      </Card>
    </div>
  )
}
