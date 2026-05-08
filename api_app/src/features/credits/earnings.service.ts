import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import {
  ConflictError,
  NotFoundError,
  ValidationError,
} from '../../shared/errors/http-errors'

export interface CreditEarningRuleRow {
  key: string
  amount: number
  label: string
  description: string | null
  is_active: boolean
  sort_order: number
  updated_at: string | null
  updated_by: string | null
}

export interface UserCreditEarningRow {
  user_id: string
  rule_key: string
  reference_id: string
  amount: number
  awarded_at: string | null
}

export const EarningRuleKey = {
  signupBonus: 'signup_bonus',
  phoneVerified: 'phone_verified',
  profileCompleted: 'profile_completed',
  firstListing: 'first_listing',
  referral: 'referral',
  dailyLogin: 'daily_login',
} as const

/** UTC date in YYYY-MM-DD form — used as the daily-login reference_id. */
function todayUtc(): string {
  return new Date().toISOString().slice(0, 10)
}

/**
 * Reads admin-managed earning rules + per-user earning ledger. The grant
 * itself happens in DB triggers + the `award_earning()` RPC, so this
 * service is purely read-only — no `award()` method on the API surface
 * to keep the trust boundary on the database.
 */
export class EarningsService {
  /** All rules, sorted by `sort_order` (admin-controlled). */
  async listRules(): Promise<CreditEarningRuleRow[]> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditEarningRules)
      .select('*')
      .order('sort_order', { ascending: true })

    if (error) throw new AppError(error.message)
    return (data ?? []) as CreditEarningRuleRow[]
  }

  /**
   * The earnings already credited to `userId`. The mobile app pairs this
   * with [listRules] to render "earned ✓ / not yet" status per rule.
   */
  async listUserEarnings(userId: string): Promise<UserCreditEarningRow[]> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.userCreditEarnings)
      .select('*')
      .eq('user_id', userId)
      .order('awarded_at', { ascending: false })

    if (error) throw new AppError(error.message)
    return (data ?? []) as UserCreditEarningRow[]
  }

  /**
   * Attribute `userId` to a referrer by their `referralCode`. Idempotent in
   * the sense that re-attribution is rejected — the column is set exactly
   * once. The actual referral payout fires later, in the DB trigger, when
   * the referee verifies their phone.
   */
  async attributeReferral(
    userId: string,
    referralCode: string,
  ): Promise<{ referrerId: string }> {
    const code = referralCode.trim().toUpperCase()
    if (code.length === 0) {
      throw new ValidationError('Referral code is required.')
    }

    const supabase = createSupabaseAdminClient()

    const { data: referrer, error: lookupError } = await supabase
      .from(Tables.users)
      .select('id')
      .eq('referral_code', code)
      .maybeSingle()

    if (lookupError) throw new AppError(lookupError.message)
    if (!referrer) throw new NotFoundError('Invalid referral code.')
    if (referrer.id === userId) {
      throw new ValidationError('You cannot refer yourself.')
    }

    const { data: me, error: meError } = await supabase
      .from(Tables.users)
      .select('id, referred_by')
      .eq('id', userId)
      .maybeSingle()

    if (meError) throw new AppError(meError.message)
    if (!me) throw new NotFoundError('User not found.')
    if (me.referred_by) {
      throw new ConflictError('A referral has already been applied.')
    }

    const { error: updateError } = await supabase
      .from(Tables.users)
      .update({ referred_by: referrer.id })
      .eq('id', userId)
      .is('referred_by', null)

    if (updateError) throw new AppError(updateError.message)

    return { referrerId: referrer.id }
  }

  /**
   * Award the daily-login bonus once per UTC calendar day. The
   * idempotency guarantee comes from the unique key
   * `(user_id, 'daily_login', YYYY-MM-DD)` on `user_credit_earnings`.
   */
  async claimDailyLogin(
    userId: string,
  ): Promise<{ awarded: boolean; amount: number; date: string }> {
    const supabase = createSupabaseAdminClient()
    const date = todayUtc()

    const { data: rule, error: ruleError } = await supabase
      .from(Tables.creditEarningRules)
      .select('amount, is_active')
      .eq('key', EarningRuleKey.dailyLogin)
      .maybeSingle()

    if (ruleError) throw new AppError(ruleError.message)
    if (!rule || !rule.is_active) {
      throw new ConflictError('Daily login bonus is not currently available.')
    }

    const { data: existing, error: existingError } = await supabase
      .from(Tables.userCreditEarnings)
      .select('user_id')
      .eq('user_id', userId)
      .eq('rule_key', EarningRuleKey.dailyLogin)
      .eq('reference_id', date)
      .maybeSingle()

    if (existingError) throw new AppError(existingError.message)
    if (existing) {
      return { awarded: false, amount: rule.amount, date }
    }

    const { error: rpcError } = await supabase.rpc('award_earning', {
      p_user_id: userId,
      p_rule_key: EarningRuleKey.dailyLogin,
      p_reference_id: date,
    })

    if (rpcError) throw new AppError(rpcError.message)

    const { data: confirm, error: confirmError } = await supabase
      .from(Tables.userCreditEarnings)
      .select('user_id')
      .eq('user_id', userId)
      .eq('rule_key', EarningRuleKey.dailyLogin)
      .eq('reference_id', date)
      .maybeSingle()

    if (confirmError) throw new AppError(confirmError.message)

    return { awarded: confirm !== null, amount: rule.amount, date }
  }
}

export const earningsService = new EarningsService()
