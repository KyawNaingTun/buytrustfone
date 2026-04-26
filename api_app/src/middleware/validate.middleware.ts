import type { Request, Response, NextFunction } from 'express'
import type { ZodSchema } from 'zod'

export const validate =
  (schema: ZodSchema, source: 'body' | 'query' = 'body') =>
  (req: Request, _res: Response, next: NextFunction) => {
    if (source === 'query') {
      req.query = schema.parse(req.query) as typeof req.query
    } else {
      req.body = schema.parse(req.body)
    }
    next()
  }
