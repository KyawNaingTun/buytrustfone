import { Router, type Request, type Response, type NextFunction } from 'express'
import { env } from '../../config/env'
import { asyncHandler } from '../../shared/utils/async-handler'
import { UnauthorizedError } from '../../shared/errors/http-errors'
import { SyncController } from './sync.controller'

function verifySyncSecret(req: Request, _res: Response, next: NextFunction) {
  const provided = req.headers['x-sync-secret']
  if (typeof provided !== 'string' || provided !== env.SYNC_SECRET) {
    throw new UnauthorizedError('Invalid sync secret')
  }
  next()
}

const controller = new SyncController()
export const syncRouter = Router()

syncRouter.post('/devices', verifySyncSecret, asyncHandler(controller.syncDevice))
