import { useCallback, useEffect, useRef, useState } from 'react'
import { ApiError, type ApiFailure, failureMessages } from '../../api/apiFailure'

export type ApiResource<T> = {
  data: T | undefined
  loading: boolean
  failure: ApiFailure | undefined
  reload: () => void
}

type Settled<T> = { key: string; version: number; data?: T; failure?: ApiFailure }

export function toFailure(error: unknown): ApiFailure {
  return error instanceof ApiError ? error.failure : { kind: 'server', message: failureMessages.server }
}

export function useApiResource<T>(key: string, load: () => Promise<T>): ApiResource<T> {
  const [version, setVersion] = useState(0)
  const [settled, setSettled] = useState<Settled<T>>()
  const latestLoad = useRef(load)

  useEffect(() => {
    latestLoad.current = load
  })

  useEffect(() => {
    let active = true
    latestLoad.current().then(
      (data) => active && setSettled({ key, version, data }),
      (error: unknown) => active && setSettled({ key, version, failure: toFailure(error) }),
    )
    return () => {
      active = false
    }
  }, [key, version])

  const reload = useCallback(() => setVersion((current) => current + 1), [])
  const sameKey = settled?.key === key
  return {
    data: sameKey ? settled.data : undefined,
    loading: !sameKey || settled.version !== version,
    failure: sameKey ? settled.failure : undefined,
    reload,
  }
}
