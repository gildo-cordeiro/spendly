import { useEffect } from 'react'

/** Sem título (telas embutidas em outra página), não mexe no título da aba. */
export function useDocumentTitle(title: string | undefined) {
  useEffect(() => {
    if (title) document.title = `${title} · Spendly`
  }, [title])
}
