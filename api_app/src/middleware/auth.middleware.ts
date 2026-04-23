import type { Request, Response, NextFunction } from 'express'
import { createSupabaseAdminClient } from '../config/supabase'
import { UnauthorizedError } from '../shared/errors/http-errors'

export async function authMiddleware(req: Request, _res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization
  if (!authHeader?.startsWith('Bearer ')) throw new UnauthorizedError('Missing token')

  const token = authHeader.split(' ')[1]
  if (!token) throw new UnauthorizedError('Missing token')

  const supabase = createSupabaseAdminClient()
  const {
    data: { user },
    error,
  } = await supabase.auth.getUser(token)
  if (error || !user) throw new UnauthorizedError('Invalid or expired token')

  req.user = user
  next()
}
