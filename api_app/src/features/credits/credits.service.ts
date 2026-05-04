import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import { logger } from '../../shared/utils/logger'
import { notificationsService } from '../notifications/notifications.service'
import {
  CreditTransactionType,
  LOW_BALANCE_THRESHOLD,
  type CreditReferenceTypeValue,
  type CreditTransactionTypeValue,
} from './credits.constants'

export interface SpendCreditsParams {
  userId: string
  amount: number
  description: string
  referenceId?: string
  referenceType?: CreditReferenceTypeValue
}

export interface AddCreditsParams {
  userId: string
  amount: number
  description: string
  type?: Exclude<CreditTransactionTypeValue, 'spend'>
  referenceId?: string
}

export interface CreditWalletRecord {
  id: string
  user_id: string
  balance: number
  updated_at: string | null
}

export interface CreditTransactionRecord {
  id: string
  user_id: string
  type: CreditTransactionTypeValue
  amount: number
  balance_after: number
  description: string
  reference_id: string | null
  reference_type: string | null
  created_at: string | null
}

export class CreditsService {
  async spend(params: SpendCreditsParams): Promise<void> {
    const supabase = createSupabaseAdminClient()
    const { error } = await supabase.rpc('spend_credits', {
      p_user_id: params.userId,
      p_amount: params.amount,
      p_description: params.description,
      ...(params.referenceId !== undefined
        ? { p_reference_id: params.referenceId }
        : {}),
      ...(params.referenceType !== undefined
        ? { p_reference_type: params.referenceType }
        : {}),
    })

    if (error) {
      if (error.message.includes('insufficient')) {
        throw new AppError(
          'Insufficient credits',
          402,
          'INSUFFICIENT_CREDITS',
        )
      }
      if (error.message.includes('wallet not found')) {
        throw new AppError(
          'Credit wallet not found',
          404,
          'WALLET_NOT_FOUND',
        )
      }
      throw new AppError(error.message)
    }

    void this.warnIfLowBalance(params.userId)
  }

  async add(params: AddCreditsParams): Promise<void> {
    const supabase = createSupabaseAdminClient()
    const { error } = await supabase.rpc('add_credits', {
      p_user_id: params.userId,
      p_amount: params.amount,
      p_description: params.description,
      p_type: params.type ?? CreditTransactionType.purchase,
      ...(params.referenceId !== undefined
        ? { p_reference_id: params.referenceId }
        : {}),
    })
    if (error) throw new AppError(error.message)
  }

  async getBalance(userId: string): Promise<number> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditWallets)
      .select('balance')
      .eq('user_id', userId)
      .maybeSingle<{ balance: number }>()

    if (error) throw new AppError(error.message)
    return data?.balance ?? 0
  }

  async getWallet(userId: string): Promise<CreditWalletRecord | null> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditWallets)
      .select('*')
      .eq('user_id', userId)
      .maybeSingle<CreditWalletRecord>()

    if (error) throw new AppError(error.message)
    return data
  }

  async getTransactions(
    userId: string,
    limit = 50,
  ): Promise<CreditTransactionRecord[]> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditTransactions)
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(limit)

    if (error) throw new AppError(error.message)
    return (data ?? []) as CreditTransactionRecord[]
  }

  async hasEnough(userId: string, amount: number): Promise<boolean> {
    const balance = await this.getBalance(userId)
    return balance >= amount
  }

  /**
   * Refund a previous spend (e.g. Safe Trading rejected). Logs as 'refund'.
   */
  async refund(params: {
    userId: string
    amount: number
    description: string
    referenceId?: string
  }): Promise<void> {
    await this.add({
      userId: params.userId,
      amount: params.amount,
      description: params.description,
      type: CreditTransactionType.refund,
      ...(params.referenceId !== undefined
        ? { referenceId: params.referenceId }
        : {}),
    })
  }

  private async warnIfLowBalance(userId: string): Promise<void> {
    try {
      const balance = await this.getBalance(userId)
      if (balance > 0 && balance < LOW_BALANCE_THRESHOLD) {
        await notificationsService.send({
          userId,
          key: 'credits.low_balance',
          params: { balance: String(balance) },
        })
      }
    } catch (err) {
      logger.warn({ err, userId }, 'low-balance notification check failed')
    }
  }
}

export const creditsService = new CreditsService()
