import { X } from 'lucide-react'
import { type ReactNode, useCallback, useEffect, useRef, useState } from 'react'
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'
import { cn } from '@/lib/utils'
import { ModalBusyContext } from './modalBusy'

const CLOSE_DURATION_MS = 200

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
  const [open, setOpen] = useState(true)
  const [opener] = useState(() => document.activeElement)
  const onCloseRef = useRef(onClose)
  const busyRef = useRef(busy)
  const innerBusy = useRef(false)
  const setInnerBusy = useCallback((value: boolean) => {
    innerBusy.current = value
  }, [])

  useEffect(() => {
    onCloseRef.current = onClose
    busyRef.current = busy
  })

  useEffect(() => {
    if (open) return
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    const timer = window.setTimeout(() => onCloseRef.current(), reduceMotion ? 0 : CLOSE_DURATION_MS)
    return () => window.clearTimeout(timer)
  }, [open])

  const handleOpenChange = (next: boolean) => {
    if (next || busyRef.current || innerBusy.current) return
    setOpen(false)
  }

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent
        showCloseButton={false}
        {...(subtitle ? {} : { 'aria-describedby': undefined })}
        onCloseAutoFocus={(event) => {
          event.preventDefault()
          const target = opener instanceof HTMLElement && opener.isConnected ? opener : document.querySelector<HTMLElement>('h1')
          target?.focus()
        }}
        className={cn(
          'flex max-h-[min(80dvh,40rem)] w-[calc(100%-2rem)] max-w-lg flex-col gap-0 overflow-hidden rounded-2xl bg-card p-0',
          'max-sm:top-auto max-sm:bottom-0 max-sm:left-0 max-sm:max-h-[85dvh] max-sm:w-full max-sm:max-w-none max-sm:translate-x-0 max-sm:translate-y-0 max-sm:rounded-b-none',
          'max-sm:data-[state=open]:slide-in-from-bottom max-sm:data-[state=closed]:slide-out-to-bottom max-sm:data-[state=open]:zoom-in-100 max-sm:data-[state=closed]:zoom-out-100',
          wide && 'sm:max-w-2xl',
          size === 'xl' && 'sm:max-w-4xl',
        )}
      >
        <DialogHeader className="flex-row items-start justify-between gap-3 border-b px-5 pt-5 pb-3.5 text-left">
          <div className="flex min-w-0 flex-col gap-1">
            <DialogTitle className="text-lg">{title}</DialogTitle>
            {subtitle ? (
              <DialogDescription className="text-xs">{subtitle}</DialogDescription>
            ) : null}
          </div>
          <DialogClose
            aria-label="Fechar"
            disabled={busy}
            className="grid size-8 shrink-0 place-items-center rounded-md text-muted-foreground outline-none hover:bg-accent hover:text-accent-foreground focus-visible:ring-[3px] focus-visible:ring-ring/50"
          >
            <X className="size-4" aria-hidden="true" />
          </DialogClose>
        </DialogHeader>
        <ModalBusyContext.Provider value={setInnerBusy}>
          <div className="details-modal-body">{children}</div>
        </ModalBusyContext.Provider>
      </DialogContent>
    </Dialog>
  )
}
