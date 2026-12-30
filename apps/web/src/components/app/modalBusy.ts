import { createContext, useContext, useEffect } from 'react'

export const ModalBusyContext = createContext<(busy: boolean) => void>(() => undefined)

export function useModalBusy(busy: boolean) {
  const setBusy = useContext(ModalBusyContext)
  useEffect(() => {
    setBusy(busy)
    return () => setBusy(false)
  }, [busy, setBusy])
}
