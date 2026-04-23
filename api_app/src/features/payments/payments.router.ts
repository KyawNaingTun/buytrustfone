import { Router } from 'express'
import { asyncHandler } from '../../shared/utils/async-handler'
import { PaymentsController } from './payments.controller'

const controller = new PaymentsController()
export const paymentsRouter = Router()

// Raw body required for Stripe signature verification —
// the raw parser is registered for this path in app.ts BEFORE express.json()
paymentsRouter.post('/webhook', asyncHandler(controller.stripeWebhook))
