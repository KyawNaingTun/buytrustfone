import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import { logger } from '../../shared/utils/logger'
import {
  CreditRateKey,
  DEFAULT_CREDIT_RATES,
  type CreditRateKeyValue,
} from './credits.constants'

export interface CreditSpendRateRow {
  key: string
  amount: number
  label: string
  description: string | null
  updated_at: string | null
  updated_by: string | null
}

interface CacheEntry {
  amount: number
  expiresAt: number
}

const CACHE_TTL_MS = 60_000

/**
 * Reads admin-managed spend rates from `credit_spend_rates` with a
 * process-local TTL cache so we don't hit the DB on every charge. When the
 * row is missing (or the DB is unreachable) we fall back to
 * {@link DEFAULT_CREDIT_RATES} so charges still succeed with the launch values.
 *
 * Edits made via the admin dashboard take effect on the next cache miss
 * — i.e. within ~60s, or immediately after `invalidate()`.
 */
export class RatesService {
  private readonly cache = new Map<string, CacheEntry>()

  /** Get a single rate. Returns the default if the DB row is missing. */
  async get(key: CreditRateKeyValue): Promise<number> {
    const now = Date.now()
    const cached = this.cache.get(key)
    if (cached && cached.expiresAt > now) return cached.amount

    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditSpendRates)
      .select('amount')
      .eq('key', key)
      .maybeSingle<{ amount: number }>()

    if (error) {
      logger.warn(
        { err: error, key },
        'failed to read credit spend rate; using default',
      )
    }

    const fallback = DEFAULT_CREDIT_RATES[key]
    if (fallback === undefined) {
      // Unknown key at compile time — shouldn't happen.
      throw new AppError(`Unknown credit spend rate: ${key}`)
    }

    const amount = data?.amount ?? fallback
    this.cache.set(key, { amount, expiresAt: now + CACHE_TTL_MS })
    return amount
  }

  /** All rates (uncached) for admin listing. */
  async listAll(): Promise<CreditSpendRateRow[]> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditSpendRates)
      .select('*')
      .order('key', { ascending: true })

    if (error) throw new AppError(error.message)
    return (data ?? []) as CreditSpendRateRow[]
  }

  /**
   * Drop one or all entries from the cache. Call after admin edits so the
   * change is visible immediately rather than after the TTL.
   */
  invalidate(key?: CreditRateKeyValue): void {
    if (key) this.cache.delete(key)
    else this.cache.clear()
  }
}

export const ratesService = new RatesService()

/** All known keys — handy for the admin UI / iteration. */
export const ALL_CREDIT_RATE_KEYS: CreditRateKeyValue[] =
  Object.values(CreditRateKey)
