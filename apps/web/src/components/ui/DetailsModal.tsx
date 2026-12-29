import { X } from 'lucide-react'
import { ModalBusyContext } from './modalBusy'
import { type ReactNode, useEffect, useCallback, useId, useLayoutEffect, useRef, useState } from 'react'

const CLOSE_DURATION_MS = 180

interface DetailsModalProps {
  title: string
  subtitle?: string
  onClose: () => void
  wide?: boolean
  size?: 'xl'
  busy?: boolean
  children: ReactNode
}

export function DetailsModal({ title, subtitle, wide, size, busy = false, onClose, children }: DetailsModalProps) {
  const titleId = useId()
  const dialogRef = useRef<HTMLDialogElement>(null)
  const onCloseRef = useRef(onClose)
  const opener = useRef<Element | null>(null)
  const [closing, setClosing] = useState(false)
  const innerBusy = useRef(false)
  const busyRef = useRef(busy)
  useEffect(() => {
    busyRef.current = busy
  })
  const setInnerBusy = useCallback((value: boolean) => {
    innerBusy.current = value
  }, [])

  useEffect(() => {
    onCloseRef.current = onClose
  })

  useLayoutEffect(() => {
    const dialog = dialogRef.current
    if (!dialog || dialog.open) return
    opener.current = document.activeElement
    if (typeof dialog.showModal === 'function') dialog.showModal()
    else dialog.setAttribute('open', '')
  }, [])

  useEffect(() => {
    const trigger = opener
    return () => {
      const target =
        trigger.current instanceof HTMLElement && trigger.current.isConnected
          ? trigger.current
          : document.querySelector<HTMLElement>('h1')
      target?.focus()
    }
  }, [])

  useEffect(() => {
    if (!closing) return
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    const timer = window.setTimeout(() => {
      dialogRef.current?.close?.()
      onCloseRef.current()
    }, reduceMotion ? 0 : CLOSE_DURATION_MS)
    return () => window.clearTimeout(timer)
  }, [closing])

  const requestClose = () => {
    if (busyRef.current || innerBusy.current) return
    setClosing(true)
  }

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      data-closing={closing || undefined}
      className={size === 'xl' ? 'details-modal details-modal-xl' : wide ? 'details-modal details-modal-wide' : 'details-modal'}
      onCancel={(event) => {
        event.preventDefault()
        requestClose()
      }}
      onClick={(event) => {
        if (event.target === event.currentTarget) requestClose()
      }}
    >
      <header className="details-modal-header">
        <div className="flex min-w-0 flex-col">
          <h2 id={titleId} className="text-lg font-semibold">{title}</h2>
          {subtitle && <p className="text-xs text-muted-foreground">{subtitle}</p>}
        </div>
        <button
          type="button"
          aria-label="Fechar"
          onClick={requestClose}
          className="grid size-8 shrink-0 place-items-center rounded-lg text-muted-foreground outline-none hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring"
        >
          <X className="size-4" aria-hidden="true" />
        </button>
      </header>
      <ModalBusyContext.Provider value={setInnerBusy}>
        <div className="details-modal-body">{children}</div>
      </ModalBusyContext.Provider>
    </dialog>
  )
}
