import { PlaceholderPage } from '../pages/PlaceholderPage'
import styles from './RouteError.module.css'

export function RouteError() {
  return (
    <main className={styles.container}>
      <PlaceholderPage
        title="Algo deu errado"
        description="Não foi possível abrir esta página. Recarregue ou volte para o início."
      />
      <a className={styles.link} href="/">
        Voltar para o início
      </a>
    </main>
  )
}
