import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import {
  ConflictError,
  ForbiddenError,
  NotFoundError,
} from '../../shared/errors/http-errors'
import { notificationsService } from '../notifications/notifications.service'
import { SafeTradingStatus, type SafeTradingStatusValue } from './safe-trading.schema'

export class SafeTradingService {
  async createRequest(params: {
    buyerId: string
    sellerId: string
    conversationId: string
  }) {
    const supabase = createSupabaseAdminClient()

    const { data, error } = await supabase
      .from(Tables.safeTradingRequests)
      .insert({
        buyer_id: params.buyerId,
        seller_id: params.sellerId,
        conversation_id: params.conversationId,
        status: SafeTradingStatus.pending,
      })
      .select()
      .single()

    if (error) throw new AppError(error.message)
    return data
  }

  async acceptRequest(requestId: string, adminId: string) {
    const supabase = createSupabaseAdminClient()

    const { data: request } = await supabase
      .from(Tables.safeTradingRequests)
      .select('id, conversation_id, buyer_id, seller_id, status')
      .eq('id', requestId)
      .single()

    if (!request) throw new NotFoundError('Safe trading request not found')
    if (request.status !== SafeTradingStatus.pending) {
      throw new ConflictError(`Request is already ${request.status}`)
    }
    if (!request.conversation_id) {
      throw new AppError('Safe trading request has no conversation')
    }

    await Promise.all([
      supabase
        .from(Tables.safeTradingRequests)
        .update({ status: SafeTradingStatus.accepted, admin_id: adminId })
        .eq('id', requestId),

      supabase
        .from(Tables.conversationParticipants)
        .upsert(
          {
            conversation_id: request.conversation_id,
            user_id: adminId,
            role: 'admin',
          },
          { onConflict: 'conversation_id,user_id' },
        ),

      supabase
        .from(Tables.conversations)
        .update({ is_group_chat: true })
        .eq('id', request.conversation_id),
    ])

    const recipients = [request.buyer_id, request.seller_id].filter(
      (id): id is string => Boolean(id),
    )
    await notificationsService.sendToMany(recipients, {
      key: 'safe_trading.accepted',
      data: {
        conversation_id: request.conversation_id,
        safe_trading_id: requestId,
      },
    })

    return { success: true }
  }

  async rejectRequest(requestId: string, adminId: string) {
    await this.transitionStatus(requestId, SafeTradingStatus.rejected, adminId)
    return { success: true }
  }

  async verifyPayment(requestId: string, adminId: string) {
    await this.transitionStatus(
      requestId,
      SafeTradingStatus.paymentVerified,
      adminId,
      'payment_verified_at',
    )
    return { success: true }
  }

  async verifyDelivery(requestId: string, adminId: string) {
    await this.transitionStatus(
      requestId,
      SafeTradingStatus.deliveryVerified,
      adminId,
      'delivery_verified_at',
    )
    return { success: true }
  }

  async complete(requestId: string, adminId: string) {
    await this.transitionStatus(
      requestId,
      SafeTradingStatus.completed,
      adminId,
      'completed_at',
    )
    return { success: true }
  }

  async dispute(requestId: string, userId: string, reason?: string) {
    const supabase = createSupabaseAdminClient()

    const { data: request } = await supabase
      .from(Tables.safeTradingRequests)
      .select('id, buyer_id, seller_id, status')
      .eq('id', requestId)
      .single()

    if (!request) throw new NotFoundError('Safe trading request not found')
    if (request.buyer_id !== userId && request.seller_id !== userId) {
      throw new ForbiddenError('Only the buyer or seller can raise a dispute')
    }
    if (
      request.status === SafeTradingStatus.completed ||
      request.status === SafeTradingStatus.rejected
    ) {
      throw new ConflictError(`Cannot dispute a ${request.status} request`)
    }

    const { error } = await supabase
      .from(Tables.safeTradingRequests)
      .update({ status: SafeTradingStatus.disputed })
      .eq('id', requestId)

    if (error) throw new AppError(error.message)

    return { success: true, reason: reason ?? null }
  }

  private async transitionStatus(
    requestId: string,
    newStatus: SafeTradingStatusValue,
    _adminId: string,
    timestampField?: string,
  ) {
    const supabase = createSupabaseAdminClient()
    const update: Record<string, unknown> = { status: newStatus }
    if (timestampField) update[timestampField] = new Date().toISOString()

    const { error } = await supabase
      .from(Tables.safeTradingRequests)
      .update(update)
      .eq('id', requestId)

    if (error) throw new AppError(error.message)
  }
}

export const safeTradingService = new SafeTradingService()
