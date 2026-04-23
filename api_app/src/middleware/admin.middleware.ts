import type { Request, Response, NextFunction } from 'express'
import { UnauthorizedError } from '../shared/errors/http-errors'

export function adminMiddleware(req: Request, _res: Response, next: NextFunction) {
  if (req.user?.app_metadata?.role !== 'admin') {
    throw new UnauthorizedError('Admin access required')
  }
  next()
}
