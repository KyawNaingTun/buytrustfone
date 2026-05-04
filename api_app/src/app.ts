import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import { env } from './config/env'
import { errorMiddleware } from './middleware/error.middleware'
import { langMiddleware } from './middleware/lang.middleware'
import { rateLimitMiddleware } from './middleware/rate-limit.middleware'
import { aiAgentRouter } from './features/ai-agent/ai-agent.router'
import { safeTradingRouter } from './features/safe-trading/safe-trading.router'
import { chatRouter } from './features/chat/chat.router'
import { searchRouter } from './features/search/search.router'
import { syncRouter } from './features/sync/sync.router'
import { paymentsRouter } from './features/payments/payments.router'
import { authRouter } from './features/auth/auth.router'
import { authHooksRouter } from './features/auth-hooks/auth-hooks.router'
import { newsNotificationsRouter } from './features/news-notifications/news-notifications.router'
import { creditsRouter } from './features/credits/credits.router'

export function createApp() {
  const app = express()

  app.use(helmet())
  app.use(
    cors({
      origin: env.ALLOWED_ORIGINS.split(','),
      credentials: true,
    }),
  )

  // Stripe webhooks and Standard Webhooks (Supabase auth hooks) need the raw
  // body for signature verification — register before express.json().
  app.use('/api/payments/webhook', express.raw({ type: 'application/json' }))
  app.use('/api/auth-hooks/send-sms', express.raw({ type: 'application/json' }))
  app.use(express.json())

  app.get('/health', (_req, res) => {
    res.json({ status: 'ok' })
  })

  app.use(rateLimitMiddleware)
  app.use(langMiddleware)

  app.use('/api/auth', authRouter)
  app.use('/api/auth-hooks', authHooksRouter)
  app.use('/api/ai-agent', aiAgentRouter)
  app.use('/api/safe-trading', safeTradingRouter)
  app.use('/api/chat', chatRouter)
  app.use('/api/search', searchRouter)
  app.use('/api/sync', syncRouter)
  app.use('/api/payments', paymentsRouter)
  app.use('/api/news-notifications', newsNotificationsRouter)
  app.use('/api/credits', creditsRouter)

  app.use(errorMiddleware)

  return app
}
