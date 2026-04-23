import type { Request, Response, NextFunction } from 'express'
import { hasContactInfo } from '../shared/utils/contact-guard'
import { ValidationError } from '../shared/errors/http-errors'

export function contactGuardMiddleware(req: Request, _res: Response, next: NextFunction) {
  const content: string = req.body?.content ?? ''
  if (hasContactInfo(content)) {
    throw new ValidationError('Sharing contact information is not allowed in chat.')
  }
  next()
}
