import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { adminMiddleware } from '../../middleware/admin.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { CreditsController } from './credits.controller'
import {
  attributeReferralSchema,
  createTopupSchema,
  rejectTopupSchema,
} from './credits.schema'

const controller = new CreditsController()
export const creditsRouter = Router()

// Public — list of active packages (anonymous browsing allowed)
creditsRouter.get('/packages', asyncHandler(controller.packages))

// Public — current spend rates (so mobile UI can display "Costs N credits")
creditsRouter.get('/rates', asyncHandler(controller.rates))

// Public — earning rules (so mobile UI can display "Earn free credits")
creditsRouter.get('/earning-rules', asyncHandler(controller.earningRules))

// Authenticated — current user's awarded earnings (paired with /earning-rules
// on the client to render "earned ✓" status per rule).
creditsRouter.get(
  '/earnings',
  asyncHandler(authMiddleware),
  asyncHandler(controller.myEarnings),
)

// Authenticated — attribute the current user to a referrer by code.
// Payout for the referrer is deferred to the phone-verification trigger.
creditsRouter.post(
  '/referral/attribute',
  asyncHandler(authMiddleware),
  validate(attributeReferralSchema),
  asyncHandler(controller.attributeReferral),
)

// Authenticated — claim today's daily-login bonus (idempotent per UTC day).
creditsRouter.post(
  '/award/daily-login',
  asyncHandler(authMiddleware),
  asyncHandler(controller.claimDailyLogin),
)

// Admin — drop the rates cache so an edit takes effect immediately
creditsRouter.post(
  '/rates/invalidate-cache',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.invalidateRatesCache),
)

// Authenticated — wallet + transactions
creditsRouter.get(
  '/wallet',
  asyncHandler(authMiddleware),
  asyncHandler(controller.wallet),
)

creditsRouter.get(
  '/balance',
  asyncHandler(authMiddleware),
  asyncHandler(controller.balance),
)

creditsRouter.get(
  '/transactions',
  asyncHandler(authMiddleware),
  asyncHandler(controller.transactions),
)

// Top-up — user
creditsRouter.post(
  '/topup',
  asyncHandler(authMiddleware),
  validate(createTopupSchema),
  asyncHandler(controller.createTopup),
)

creditsRouter.get(
  '/topup',
  asyncHandler(authMiddleware),
  asyncHandler(controller.listMyTopups),
)

// Top-up — admin
creditsRouter.post(
  '/topup/:id/approve',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.approveTopup),
)

creditsRouter.post(
  '/topup/:id/reject',
  asyncHandler(authMiddleware),
  adminMiddleware,
  validate(rejectTopupSchema),
  asyncHandler(controller.rejectTopup),
)
