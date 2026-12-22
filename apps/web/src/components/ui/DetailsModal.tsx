import { X } from 'lucide-react'
import { type ReactNode, useEffect, useId, useRef, useState } from 'react'

const CLOSE_DURATION_MS = 180

interface DetailsModalProps {
  title: string
  subtitle?: string
  onClose: () => void
  children: ReactNode
}

export function DetailsModal({ title, subtitle, onClose, children }: DetailsModalProps) {
  const titleId = useId()
  const dialogRef = useRef<HTMLDialogElement>(null)
  const onCloseRef = useRef(onClose)
  const opener = useRef<Element | null>(null)
  const [closing, setClosing] = useState(false)

  useEffect(() => {
    onCloseRef.current = onClose
  })

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog || dialog.open) return
    opener.current = document.activeElement
    if (typeof dialog.showModal === 'function') dialog.showModal()
    else dialog.setAttribute('open', '')
  }, [])

  useEffect(() => {
    if (!closing) return
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    const timer = window.setTimeout(() => {
      dialogRef.current?.close?.()
      onCloseRef.current()
      if (opener.current instanceof HTMLElement) opener.current.focus()
    }, reduceMotion ? 0 : CLOSE_DURATION_MS)
    return () => window.clearTimeout(timer)
  }, [closing])

  const requestClose = () => setClosing(true)

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      data-closing={closing || undefined}
      className="details-modal"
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
      <div className="details-modal-body">{children}</div>
    </dialog>
  )
}
