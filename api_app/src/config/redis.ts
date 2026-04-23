import Redis from 'ioredis'
import { env } from './env'

export const redis = new Redis(env.REDIS_URL, {
  maxRetriesPerRequest: 3,
  enableReadyCheck: true,
  lazyConnect: false,
})

redis.on('error', (err) => {
  // Logger not imported here to avoid a circular dependency with config — stderr is fine.
  console.error('[redis] connection error:', err.message)
})
