import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { adminMiddleware } from '../../middleware/admin.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { NewsNotificationsController } from './news-notifications.controller'
import {
  createNewsNotificationSchema,
  updateNewsNotificationSchema,
} from './news-notifications.schema'

const controller = new NewsNotificationsController()
export const newsNotificationsRouter = Router()

newsNotificationsRouter.get(
  '/',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.list),
)

newsNotificationsRouter.get(
  '/:id',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.get),
)

newsNotificationsRouter.post(
  '/',
  asyncHandler(authMiddleware),
  adminMiddleware,
  validate(createNewsNotificationSchema),
  asyncHandler(controller.create),
)

newsNotificationsRouter.put(
  '/:id',
  asyncHandler(authMiddleware),
  adminMiddleware,
  validate(updateNewsNotificationSchema),
  asyncHandler(controller.update),
)

newsNotificationsRouter.delete(
  '/:id',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.remove),
)

newsNotificationsRouter.post(
  '/:id/send',
  asyncHandler(authMiddleware),
  adminMiddleware,
  asyncHandler(controller.send),
)
