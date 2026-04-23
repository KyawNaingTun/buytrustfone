import type { Request, Response } from 'express'
import { paymentsService } from './payments.service'
import { ValidationError } from '../../shared/errors/http-errors'

export class PaymentsController {
  stripeWebhook = async (req: Request, res: Response) => {
    const signature = req.headers['stripe-signature']
    if (typeof signature !== 'string') {
      throw new ValidationError('Missing Stripe signature header')
    }
    if (!Buffer.isBuffer(req.body)) {
      throw new ValidationError('Stripe webhook requires raw body')
    }

    await paymentsService.handleStripeWebhook(req.body, signature)
    res.json({ received: true })
  }
}
