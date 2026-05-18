import { useEffect, useState } from 'react'
import type { Address } from 'viem'
import { loadBooks, loadPools, type BookRecord, type PoolRecord } from '@/lib/book3'

export function useBook3Data(account?: Address) {
  const [books, setBooks] = useState<BookRecord[]>([])
  const [pools, setPools] = useState<PoolRecord[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [version, setVersion] = useState(0)

  useEffect(() => {
    let cancelled = false

    Promise.all([loadBooks(account), loadPools()])
      .then(([nextBooks, nextPools]) => {
        if (cancelled) return
        setBooks(nextBooks)
        setPools(nextPools)
      })
      .catch((nextError: unknown) => {
        if (cancelled) return
        setError(nextError instanceof Error ? nextError.message : 'Failed to load Book3 data')
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })

    return () => {
      cancelled = true
    }
  }, [account, version])

  return {
    books,
    pools,
    loading,
    error,
    refresh: () => setVersion((value) => value + 1),
  }
}
