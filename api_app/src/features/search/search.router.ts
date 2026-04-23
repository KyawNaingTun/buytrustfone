import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { SearchController } from './search.controller'

const controller = new SearchController()
export const searchRouter = Router()

searchRouter.get(
  '/devices',
  asyncHandler(authMiddleware),
  asyncHandler(controller.searchDevices),
)
