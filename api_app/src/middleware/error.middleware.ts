import type { Request, Response, NextFunction } from 'express'
import { ZodError } from 'zod'
import { AppError } from '../shared/errors/app-error'
import { logger } from '../shared/utils/logger'

export function errorMiddleware(
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction,
) {
  if (err instanceof ZodError) {
    return res.status(422).json({ error: 'Validation failed', details: err.flatten() })
  }
  if (err instanceof AppError) {
    if (err.statusCode >= 500) logger.error(err)
    return res.status(err.statusCode).json({ error: err.message, code: err.code })
  }
  logger.error(err)
  return res.status(500).json({ error: 'Internal server error' })
}
