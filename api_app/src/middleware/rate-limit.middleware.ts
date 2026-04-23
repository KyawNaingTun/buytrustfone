import type { Request, Response, NextFunction } from 'express'
import { redis } from '../config/redis'
import { AppError } from '../shared/errors/app-error'

export async function rateLimitMiddleware(req: Request, res: Response, next: NextFunction) {
  const ip = req.ip ?? 'unknown'
  const key = `rate:${ip}`
  const limit = 200
  const window = 60

  const current = await redis.incr(key)
  if (current === 1) await redis.expire(key, window)
  if (current > limit) throw new AppError('Too many requests', 429, 'RATE_LIMITED')

  res.setHeader('X-RateLimit-Limit', limit)
  res.setHeader('X-RateLimit-Remaining', Math.max(0, limit - current))
  next()
}
