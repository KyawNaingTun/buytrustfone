import type { Request, Response, NextFunction } from 'express'
import type { ZodSchema } from 'zod'

export const validate =
  (schema: ZodSchema, source: 'body' | 'query' = 'body') =>
  (req: Request, _res: Response, next: NextFunction) => {
    if (source === 'query') {
      // In Express 5, req.query is a getter-only property and cannot be
      // reassigned. Stash the parsed result on req.validatedQuery instead.
      req.validatedQuery = schema.parse(req.query)
    } else {
      req.body = schema.parse(req.body)
    }
    next()
  }
