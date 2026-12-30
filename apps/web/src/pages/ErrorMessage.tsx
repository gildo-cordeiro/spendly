import { TriangleAlert } from 'lucide-react'
import type { ApiFailure } from '../api/apiFailure'
import { Button } from '../components/app'

export function ErrorMessage({ failure, onRetry }: { failure: ApiFailure; onRetry: () => void }) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-4 text-sm text-destructive-text" role="alert">
      <p className="flex items-center gap-2">
        <TriangleAlert className="size-4 shrink-0" aria-hidden="true" />
        {failure.message}
      </p>
      <Button variant="secondary" onClick={onRetry}>
        Tentar de novo
      </Button>
    </div>
  )
}
