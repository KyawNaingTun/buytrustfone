import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { adminMiddleware } from '../../middleware/admin.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { CreditsController } from './credits.controller'
import { createTopupSchema, rejectTopupSchema } from './credits.schema'

const controller = new CreditsController()
export const creditsRouter = Router()

// Public — list of active packages (anonymous browsing allowed)
creditsRouter.get('/packages', asyncHandler(controller.packages))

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
