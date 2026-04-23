import type Stripe from 'stripe'
import { stripe } from '../../config/stripe'
import { env } from '../../config/env'
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { ValidationError } from '../../shared/errors/http-errors'
import { logger } from '../../shared/utils/logger'

export class PaymentsService {
  async handleStripeWebhook(rawBody: Buffer, signature: string) {
    let event: Stripe.Event
    try {
      event = stripe.webhooks.constructEvent(rawBody, signature, env.STRIPE_WEBHOOK_SECRET)
    } catch {
      throw new ValidationError('Invalid Stripe webhook signature')
    }

    switch (event.type) {
      case 'payment_intent.succeeded':
        await this.handlePaymentSucceeded(event.data.object)
        break
      case 'payment_intent.payment_failed':
        await this.handlePaymentFailed(event.data.object)
        break
      default:
        logger.debug({ eventType: event.type }, 'unhandled stripe event')
    }
  }

  private async handlePaymentSucceeded(intent: Stripe.PaymentIntent) {
    const safeTradingRequestId = intent.metadata['safe_trading_request_id']
    if (!safeTradingRequestId) return

    const supabase = createSupabaseAdminClient()
    await supabase
      .from(Tables.safeTradingRequests)
      .update({
        status: 'payment_verified',
        payment_verified_at: new Date().toISOString(),
      })
      .eq('id', safeTradingRequestId)
  }

  private async handlePaymentFailed(intent: Stripe.PaymentIntent) {
    logger.warn(
      {
        intentId: intent.id,
        safeTradingRequestId: intent.metadata['safe_trading_request_id'],
        lastError: intent.last_payment_error?.message,
      },
      'stripe payment failed',
    )
  }
}

export const paymentsService = new PaymentsService()
