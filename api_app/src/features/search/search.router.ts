import { Router } from 'express'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { SearchController } from './search.controller'
import { searchDevicesQuerySchema } from './search.schema'

const controller = new SearchController()
export const searchRouter = Router()

// Public search — no auth required.
searchRouter.get(
  '/devices',
  validate(searchDevicesQuerySchema, 'query'),
  asyncHandler(controller.searchDevices),
)
