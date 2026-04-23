import { Router } from 'express'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { AuthController } from './auth.controller'
import { loginSchema } from './auth.schema'

const controller = new AuthController()
export const authRouter = Router()

authRouter.post('/login', validate(loginSchema), asyncHandler(controller.login))
