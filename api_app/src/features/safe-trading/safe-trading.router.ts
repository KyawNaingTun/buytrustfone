import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { adminMiddleware } from '../../middleware/admin.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { SafeTradingController } from './safe-trading.controller'
import { createRequestSchema, disputeRequestSchema } from './safe-trading.schema'

const controller = new SafeTradingController()
export const safeTradingRouter = Router()

safeTradingRouter.post(
  '/request',
  asyncHandler(authMiddleware),
  validate(createRequestSchema),
  asyncHandler(controller.createRequest),
)

safeTradingRouter.post(
  '/:id/accept',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.accept),
)

safeTradingRouter.post(
  '/:id/reject',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.reject),
)

safeTradingRouter.post(
  '/:id/verify-payment',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.verifyPayment),
)

safeTradingRouter.post(
  '/:id/verify-delivery',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.verifyDelivery),
)

safeTradingRouter.post(
  '/:id/complete',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.complete),
)

safeTradingRouter.post(
  '/:id/dispute',
  asyncHandler(authMiddleware),
  validate(disputeRequestSchema),
  asyncHandler(controller.dispute),
)
