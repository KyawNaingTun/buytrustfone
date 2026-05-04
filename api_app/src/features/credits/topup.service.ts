import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import {
  ConflictError,
  NotFoundError,
  ValidationError,
} from '../../shared/errors/http-errors'
import { logger } from '../../shared/utils/logger'
import { notificationsService } from '../notifications/notifications.service'
import { creditsService } from './credits.service'
import {
  CreditTransactionType,
  TopupStatus,
  type PaymentMethodValue,
} from './credits.constants'

interface CreditPackageRow {
  id: string
  name: string
  name_my: string
  credits: number
  bonus: number
  price_mmk: number
}

export interface TopupRequestRecord {
  id: string
  user_id: string
  package_id: string | null
  credits: number
  amount_mmk: number
  payment_method: string
  payment_ref: string | null
  screenshot_url: string | null
  status: 'pending' | 'approved' | 'rejected'
  approved_by: string | null
  approved_at: string | null
  rejected_at: string | null
  note: string | null
  created_at: string | null
}

export class TopupService {
  async listPackages() {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.creditPackages)
      .select('*')
      .eq('is_active', true)
      .order('sort_order', { ascending: true })

    if (error) throw new AppError(error.message)
    return data ?? []
  }

  async createRequest(params: {
    userId: string
    packageId: string
    paymentMethod: PaymentMethodValue
    paymentRef?: string
    screenshotUrl?: string
  }): Promise<TopupRequestRecord> {
    if (!params.paymentRef && !params.screenshotUrl) {
      throw new ValidationError(
        'Provide either a payment reference or a screenshot.',
      )
    }

    const supabase = createSupabaseAdminClient()

    const { data: pkg, error: pkgErr } = await supabase
      .from(Tables.creditPackages)
      .select('id, name, name_my, credits, bonus, price_mmk')
      .eq('id', params.packageId)
      .eq('is_active', true)
      .maybeSingle<CreditPackageRow>()

    if (pkgErr) throw new AppError(pkgErr.message)
    if (!pkg) throw new NotFoundError('Package not found or inactive')

    const totalCredits = pkg.credits + pkg.bonus

    const { data: request, error } = await supabase
      .from(Tables.topupRequests)
      .insert({
        user_id: params.userId,
        package_id: params.packageId,
        credits: totalCredits,
        amount_mmk: pkg.price_mmk,
        payment_method: params.paymentMethod,
        payment_ref: params.paymentRef ?? null,
        screenshot_url: params.screenshotUrl ?? null,
        status: TopupStatus.pending,
      })
      .select()
      .single<TopupRequestRecord>()

    if (error || !request) {
      throw new AppError(error?.message ?? 'Failed to create top-up request')
    }

    void this.notifyAdminsNewRequest({
      requestId: request.id,
      userId: params.userId,
      packageName: pkg.name,
      credits: totalCredits,
      amountMmk: pkg.price_mmk,
    })

    return request
  }

  async approveRequest(
    requestId: string,
    adminId: string,
  ): Promise<TopupRequestRecord> {
    const supabase = createSupabaseAdminClient()

    const { data: request, error: fetchErr } = await supabase
      .from(Tables.topupRequests)
      .select('*')
      .eq('id', requestId)
      .maybeSingle<TopupRequestRecord>()

    if (fetchErr) throw new AppError(fetchErr.message)
    if (!request) throw new NotFoundError('Top-up request not found')
    if (request.status !== TopupStatus.pending) {
      throw new ConflictError(`Already ${request.status}`)
    }

    await creditsService.add({
      userId: request.user_id,
      amount: request.credits,
      description: `Top-up approved — ${request.credits} credits`,
      type: CreditTransactionType.purchase,
      referenceId: requestId,
    })

    const { data: updated, error: updateErr } = await supabase
      .from(Tables.topupRequests)
      .update({
        status: TopupStatus.approved,
        approved_by: adminId,
        approved_at: new Date().toISOString(),
      })
      .eq('id', requestId)
      .select()
      .single<TopupRequestRecord>()

    if (updateErr || !updated) {
      throw new AppError(updateErr?.message ?? 'Failed to approve top-up')
    }

    await notificationsService.send({
      userId: request.user_id,
      key: 'credits.topup_approved',
      params: { amount: String(request.credits) },
      data: { topup_request_id: requestId },
    })

    return updated
  }

  async rejectRequest(
    requestId: string,
    adminId: string,
    note: string,
  ): Promise<TopupRequestRecord> {
    const supabase = createSupabaseAdminClient()

    const { data: request, error: fetchErr } = await supabase
      .from(Tables.topupRequests)
      .select('*')
      .eq('id', requestId)
      .maybeSingle<TopupRequestRecord>()

    if (fetchErr) throw new AppError(fetchErr.message)
    if (!request) throw new NotFoundError('Top-up request not found')
    if (request.status !== TopupStatus.pending) {
      throw new ConflictError(`Already ${request.status}`)
    }

    const { data: updated, error: updateErr } = await supabase
      .from(Tables.topupRequests)
      .update({
        status: TopupStatus.rejected,
        approved_by: adminId,
        rejected_at: new Date().toISOString(),
        note,
      })
      .eq('id', requestId)
      .select()
      .single<TopupRequestRecord>()

    if (updateErr || !updated) {
      throw new AppError(updateErr?.message ?? 'Failed to reject top-up')
    }

    await notificationsService.send({
      userId: request.user_id,
      key: 'credits.topup_rejected',
      params: { reason: note },
      data: { topup_request_id: requestId },
    })

    return updated
  }

  async listMyRequests(userId: string, limit = 50) {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.topupRequests)
      .select('*')
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .limit(limit)

    if (error) throw new AppError(error.message)
    return data ?? []
  }

  private async notifyAdminsNewRequest(params: {
    requestId: string
    userId: string
    packageName: string
    credits: number
    amountMmk: number
  }) {
    try {
      const adminIds = await this.getAdminUserIds()
      if (adminIds.length === 0) return

      await notificationsService.sendToMany(adminIds, {
        key: 'credits.topup_requested',
        params: {
          package: params.packageName,
          credits: String(params.credits),
          amount_mmk: String(params.amountMmk),
        },
        data: { topup_request_id: params.requestId },
      })
    } catch (err) {
      logger.warn(
        { err, requestId: params.requestId },
        'failed to notify admins of new top-up request',
      )
    }
  }

  private async getAdminUserIds(): Promise<string[]> {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase.auth.admin.listUsers({
      page: 1,
      perPage: 200,
    })
    if (error) {
      logger.warn({ err: error }, 'auth.admin.listUsers failed')
      return []
    }
    return (data?.users ?? [])
      .filter(
        (u) =>
          ((u.app_metadata as Record<string, unknown> | undefined)
            ?.role as string | undefined) === 'admin',
      )
      .map((u) => u.id)
  }
}

export const topupService = new TopupService()
