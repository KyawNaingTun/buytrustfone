# CLAUDE.md — Marketplace API Backend (Bun + Express + TypeScript)

> This file is the source of truth for Claude Code when working on this project.
> Read it fully before making any changes to the codebase.

---

## Project Overview

The dedicated API backend for the second-hand mobile phone marketplace. It handles all operations that cannot run on the client — AI Agent conversations, contact-info scanning, safe trading state transitions, group chat management, Elasticsearch sync, payment webhooks, and push notifications.

**Clients that call this API:**
- Flutter mobile app (buyers and sellers)
- Next.js admin dashboard (admin operations)

**This backend does NOT serve HTML. It is a pure JSON REST API.**

---

## Tech Stack

| Layer | Technology |
|---|---|
| Runtime | Bun |
| Framework | Express.js |
| Language | TypeScript (strict mode) |
| Database client | Supabase JS SDK (`@supabase/supabase-js`) |
| Auth verification | Supabase JWT (`@supabase/supabase-js` + `jsonwebtoken`) |
| AI Agent | Anthropic SDK (`@anthropic-ai/sdk`) |
| Search sync | Elasticsearch client (`@elastic/elasticsearch`) |
| Cache / rate limit | Redis (`ioredis`) |
| Push notifications | Firebase Admin SDK (`firebase-admin`) |
| Payment webhooks | Stripe SDK (`stripe`) |
| Validation | Zod |
| Logging | Pino |
| Testing | Bun test runner (`bun test`) |

---

## Runtime — Bun

This project runs on **Bun**, not Node.js. All commands use `bun` instead of `node` / `npm` / `npx`.

```bash
# Install dependencies
bun install

# Development (with hot reload)
bun run dev          # bun --hot src/index.ts

# Production
bun run start        # bun src/index.ts

# Run tests
bun test

# Run a single test file
bun test src/features/ai-agent/ai-agent.service.test.ts

# Type check
bun run typecheck    # tsc --noEmit

# Add a package
bun add <package>
bun add -d <package>  # dev dependency
```

Never use `npm`, `npx`, `yarn`, or `node` commands — always `bun`.

---

## Project Structure

```
src/
├── index.ts                        # Entry point — creates app, starts server
├── app.ts                          # Express app factory — registers middleware + routes
├── config/
│   ├── env.ts                      # Zod-validated environment variables (single source of truth)
│   ├── supabase.ts                 # Supabase admin client (service role key)
│   ├── redis.ts                    # ioredis client singleton
│   ├── elasticsearch.ts            # Elasticsearch client singleton
│   ├── firebase.ts                 # Firebase Admin SDK init
│   └── anthropic.ts                # Anthropic SDK client singleton
├── middleware/
│   ├── auth.middleware.ts          # Verify Supabase JWT — attaches user to req
│   ├── admin.middleware.ts         # Verify role === 'admin' in JWT claims
│   ├── rate-limit.middleware.ts    # Redis-backed rate limiter
│   ├── contact-guard.middleware.ts # Scan message content for contact info
│   ├── validate.middleware.ts      # Zod request body/query validation
│   └── error.middleware.ts         # Global Express error handler
├── features/
│   ├── ai-agent/
│   │   ├── ai-agent.router.ts
│   │   ├── ai-agent.controller.ts
│   │   ├── ai-agent.service.ts     # Claude API calls + conversation management
│   │   ├── ai-agent.schema.ts      # Zod schemas for request/response
│   │   └── ai-agent.service.test.ts
│   ├── safe-trading/
│   │   ├── safe-trading.router.ts
│   │   ├── safe-trading.controller.ts
│   │   ├── safe-trading.service.ts # State transitions + group chat management
│   │   ├── safe-trading.schema.ts
│   │   └── safe-trading.service.test.ts
│   ├── chat/
│   │   ├── chat.router.ts
│   │   ├── chat.controller.ts
│   │   ├── chat.service.ts         # Server-side contact-info enforcement
│   │   └── chat.schema.ts
│   ├── search/
│   │   ├── search.router.ts
│   │   ├── search.controller.ts
│   │   ├── search.service.ts       # Elasticsearch query builder
│   │   └── search.schema.ts
│   ├── sync/
│   │   ├── sync.router.ts          # Webhook endpoint for Supabase DB events
│   │   ├── sync.controller.ts
│   │   └── sync.service.ts         # Syncs device changes to Elasticsearch
│   ├── payments/
│   │   ├── payments.router.ts
│   │   ├── payments.controller.ts
│   │   └── payments.service.ts     # Stripe webhook handling
│   └── notifications/
│       ├── notifications.service.ts # FCM push notification sender
│       └── notifications.schema.ts
├── shared/
│   ├── supabase/
│   │   ├── tables.ts               # Table name constants (mirrors Flutter + admin projects)
│   │   └── supabase-admin.ts       # Service-role client helpers
│   ├── errors/
│   │   ├── app-error.ts            # Base AppError class
│   │   └── http-errors.ts          # NotFoundError, UnauthorizedError, etc.
│   └── utils/
│       ├── contact-guard.ts        # Regex scanner for contact info in messages
│       ├── logger.ts               # Pino logger instance
│       └── async-handler.ts        # Wraps async route handlers — eliminates try/catch boilerplate
└── types/
    ├── express.d.ts                # Augments Express Request with `req.user`
    └── database.types.ts           # Copy of Supabase-generated types (keep in sync with admin project)
```

---

## Environment Variables

All env vars are validated at startup using Zod. The app **will not start** if any required variable is missing.

```typescript
// config/env.ts
import { z } from 'zod'

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.string().default('3000'),

  // Supabase
  SUPABASE_URL: z.string().url(),
  SUPABASE_ANON_KEY: z.string(),
  SUPABASE_SERVICE_ROLE_KEY: z.string(), // Bypasses RLS — server-only, never expose

  // Anthropic
  ANTHROPIC_API_KEY: z.string(),

  // Redis
  REDIS_URL: z.string().url(),

  // Elasticsearch
  ELASTICSEARCH_URL: z.string().url(),
  ELASTICSEARCH_API_KEY: z.string().optional(),

  // Firebase
  FIREBASE_PROJECT_ID: z.string(),
  FIREBASE_CLIENT_EMAIL: z.string().email(),
  FIREBASE_PRIVATE_KEY: z.string(),

  // Stripe
  STRIPE_SECRET_KEY: z.string(),
  STRIPE_WEBHOOK_SECRET: z.string(),

  // Security
  ALLOWED_ORIGINS: z.string(), // comma-separated e.g. "https://admin.yourapp.com"
})

export const env = envSchema.parse(process.env)
```

```bash
# .env (never commit this file)
NODE_ENV=development
PORT=3000

SUPABASE_URL=https://xxxx.supabase.co
SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...   # Has full DB access — guard carefully

ANTHROPIC_API_KEY=sk-ant-...

REDIS_URL=redis://localhost:6379

ELASTICSEARCH_URL=http://localhost:9200
ELASTICSEARCH_API_KEY=

FIREBASE_PROJECT_ID=your-project
FIREBASE_CLIENT_EMAIL=firebase-adminsdk@your-project.iam.gserviceaccount.com
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."

STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...

ALLOWED_ORIGINS=http://localhost:3001,https://admin.yourapp.com
```

---

## Express App Setup

```typescript
// src/app.ts
import express from 'express'
import cors from 'cors'
import helmet from 'helmet'
import { env } from './config/env'
import { errorMiddleware } from './middleware/error.middleware'
import { rateLimitMiddleware } from './middleware/rate-limit.middleware'
import { aiAgentRouter } from './features/ai-agent/ai-agent.router'
import { safeTradingRouter } from './features/safe-trading/safe-trading.router'
import { chatRouter } from './features/chat/chat.router'
import { searchRouter } from './features/search/search.router'
import { syncRouter } from './features/sync/sync.router'
import { paymentsRouter } from './features/payments/payments.router'

export function createApp() {
  const app = express()

  // Security
  app.use(helmet())
  app.use(cors({
    origin: env.ALLOWED_ORIGINS.split(','),
    credentials: true,
  }))

  // Body parsing — NOTE: Stripe webhooks need raw body, register before json()
  app.use('/api/payments/webhook', express.raw({ type: 'application/json' }))
  app.use(express.json())

  // Global rate limit
  app.use(rateLimitMiddleware)

  // Health check (no auth required)
  app.get('/health', (_, res) => res.json({ status: 'ok' }))

  // Routes
  app.use('/api/ai-agent', aiAgentRouter)
  app.use('/api/safe-trading', safeTradingRouter)
  app.use('/api/chat', chatRouter)
  app.use('/api/search', searchRouter)
  app.use('/api/sync', syncRouter)
  app.use('/api/payments', paymentsRouter)

  // Global error handler — must be last
  app.use(errorMiddleware)

  return app
}
```

```typescript
// src/index.ts
import { createApp } from './app'
import { env } from './config/env'
import { logger } from './shared/utils/logger'

const app = createApp()
app.listen(env.PORT, () => {
  logger.info(`API backend running on port ${env.PORT} [${env.NODE_ENV}]`)
})
```

---

## Authentication Middleware

Every protected route verifies the Supabase JWT sent by Flutter or the admin dashboard.

```typescript
// middleware/auth.middleware.ts
import type { Request, Response, NextFunction } from 'express'
import { createSupabaseAdminClient } from '../config/supabase'
import { UnauthorizedError } from '../shared/errors/http-errors'

export async function authMiddleware(req: Request, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization
  if (!authHeader?.startsWith('Bearer ')) throw new UnauthorizedError('Missing token')

  const token = authHeader.split(' ')[1]
  const supabase = createSupabaseAdminClient()

  const { data: { user }, error } = await supabase.auth.getUser(token)
  if (error || !user) throw new UnauthorizedError('Invalid or expired token')

  req.user = user  // Augmented via types/express.d.ts
  next()
}

// middleware/admin.middleware.ts
export function adminMiddleware(req: Request, res: Response, next: NextFunction) {
  if (req.user?.app_metadata?.role !== 'admin') {
    throw new UnauthorizedError('Admin access required')
  }
  next()
}
```

```typescript
// types/express.d.ts
import type { User } from '@supabase/supabase-js'

declare global {
  namespace Express {
    interface Request {
      user?: User
    }
  }
}
```

---

## Supabase Client

Use the **service role client** server-side — it bypasses RLS and has full DB access.

```typescript
// config/supabase.ts
import { createClient } from '@supabase/supabase-js'
import { env } from './env'
import type { Database } from '../types/database.types'

// Service role client — bypasses RLS. Server-side only. Never expose to clients.
export function createSupabaseAdminClient() {
  return createClient<Database>(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, {
    auth: { autoRefreshToken: false, persistSession: false },
  })
}
```

---

## Table Name Constants

```typescript
// shared/supabase/tables.ts
export const Tables = {
  users: 'users',
  devices: 'devices',
  deviceImages: 'device_images',
  conversations: 'conversations',
  conversationParticipants: 'conversation_participants',
  messages: 'messages',
  ratings: 'ratings',
  brands: 'brands',
  categories: 'categories',
  conditions: 'conditions',
  safeTradingRequests: 'safe_trading_requests',
} as const
```

Always use `Tables.*` — never hardcode table name strings.

---

## Error Handling

Use a consistent `AppError` class. The global error middleware handles all thrown errors.

```typescript
// shared/errors/app-error.ts
export class AppError extends Error {
  constructor(
    public message: string,
    public statusCode: number = 500,
    public code?: string,
  ) {
    super(message)
    this.name = 'AppError'
  }
}

// shared/errors/http-errors.ts
export class NotFoundError extends AppError {
  constructor(msg = 'Not found') { super(msg, 404, 'NOT_FOUND') }
}
export class UnauthorizedError extends AppError {
  constructor(msg = 'Unauthorized') { super(msg, 401, 'UNAUTHORIZED') }
}
export class ForbiddenError extends AppError {
  constructor(msg = 'Forbidden') { super(msg, 403, 'FORBIDDEN') }
}
export class ValidationError extends AppError {
  constructor(msg: string) { super(msg, 422, 'VALIDATION_ERROR') }
}
export class ConflictError extends AppError {
  constructor(msg: string) { super(msg, 409, 'CONFLICT') }
}

// middleware/error.middleware.ts
import type { Request, Response, NextFunction } from 'express'
import { AppError } from '../shared/errors/app-error'
import { logger } from '../shared/utils/logger'
import { ZodError } from 'zod'

export function errorMiddleware(err: unknown, req: Request, res: Response, next: NextFunction) {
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
```

Use `asyncHandler` to avoid try/catch in every route:

```typescript
// shared/utils/async-handler.ts
import type { Request, Response, NextFunction, RequestHandler } from 'express'

export const asyncHandler =
  (fn: RequestHandler) => (req: Request, res: Response, next: NextFunction) =>
    Promise.resolve(fn(req, res, next)).catch(next)
```

---

## Validation Middleware

```typescript
// middleware/validate.middleware.ts
import type { Request, Response, NextFunction } from 'express'
import { type ZodSchema } from 'zod'

export const validate = (schema: ZodSchema) =>
  (req: Request, res: Response, next: NextFunction) => {
    req.body = schema.parse(req.body)  // throws ZodError → caught by errorMiddleware
    next()
  }
```

---

## Feature: AI Agent

The AI Agent helps sellers create device listings conversationally via Claude API.

**Endpoint:** `POST /api/ai-agent/message`
**Auth:** Bearer token (any authenticated user)

```typescript
// features/ai-agent/ai-agent.schema.ts
import { z } from 'zod'

export const aiAgentMessageSchema = z.object({
  session_id: z.string().uuid(),
  message: z.string().min(1).max(2000),
  image: z.string().optional(),           // base64-encoded image from Flutter
  history: z.array(z.object({
    role: z.enum(['user', 'assistant']),
    content: z.string(),
  })).default([]),
})
```

```typescript
// features/ai-agent/ai-agent.service.ts
import Anthropic from '@anthropic-ai/sdk'
import { anthropic } from '../../config/anthropic'

const SYSTEM_PROMPT = `You are a helpful assistant guiding a seller to list their second-hand mobile device on a marketplace.
Ask for: device name, brand, model, year, condition, price, RAM, storage, battery, camera, display, processor, warranty, and up to 3 photos.
When you have collected all required information, respond with a JSON block wrapped in <listing_data>...</listing_data> tags.
Be conversational and friendly. Ask one or two questions at a time — do not overwhelm the seller.
Respond in the same language the user writes in.`

export class AiAgentService {
  async sendMessage(params: {
    message: string
    image?: string
    history: Array<{ role: 'user' | 'assistant'; content: string }>
  }) {
    const userContent: Anthropic.MessageParam['content'] = image
      ? [
          { type: 'image', source: { type: 'base64', media_type: 'image/jpeg', data: params.image! } },
          { type: 'text', text: params.message },
        ]
      : params.message

    const response = await anthropic.messages.create({
      model: 'claude-sonnet-4-20250514',
      max_tokens: 1024,
      system: SYSTEM_PROMPT,
      messages: [
        ...params.history.map(h => ({ role: h.role, content: h.content })),
        { role: 'user', content: userContent },
      ],
    })

    const replyText = response.content
      .filter(b => b.type === 'text')
      .map(b => b.text)
      .join('')

    // Check if AI has collected all info and returned structured data
    const listingDataMatch = replyText.match(/<listing_data>([\s\S]*?)<\/listing_data>/)
    const deviceDraft = listingDataMatch
      ? JSON.parse(listingDataMatch[1].trim())
      : null

    return {
      reply: replyText.replace(/<listing_data>[\s\S]*?<\/listing_data>/, '').trim(),
      device_draft: deviceDraft,
      is_complete: deviceDraft !== null,
    }
  }
}
```

```typescript
// features/ai-agent/ai-agent.router.ts
import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { validate } from '../../middleware/validate.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { AiAgentController } from './ai-agent.controller'
import { aiAgentMessageSchema } from './ai-agent.schema'

const controller = new AiAgentController()
export const aiAgentRouter = Router()

aiAgentRouter.post(
  '/message',
  authMiddleware,
  validate(aiAgentMessageSchema),
  asyncHandler(controller.sendMessage),
)
```

---

## Feature: Contact Info Guard

Runs server-side on all outgoing chat messages as a second enforcement layer (Flutter is the first).

```typescript
// shared/utils/contact-guard.ts
const PATTERNS = {
  phone: /(\+?[\d\s\-\(\)]{9,15})/g,
  email: /[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}/gi,
  lineId: /\bline\s*id\s*[:\-]?\s*\S+/gi,
  telegram: /\bt\.me\/\S+|\btelegram\s*[:\-]?\s*\S+/gi,
  whatsapp: /\bwa\.me\/\S+|\bwhatsapp\s*[:\-]?\s*\S+/gi,
}

export function hasContactInfo(text: string): boolean {
  return Object.values(PATTERNS).some(re => { re.lastIndex = 0; return re.test(text) })
}

export function redactContactInfo(text: string): string {
  return text
    .replace(PATTERNS.phone, '[phone removed]')
    .replace(PATTERNS.email, '[email removed]')
    .replace(PATTERNS.lineId, '[Line ID removed]')
    .replace(PATTERNS.telegram, '[Telegram removed]')
    .replace(PATTERNS.whatsapp, '[WhatsApp removed]')
}
```

```typescript
// middleware/contact-guard.middleware.ts
import type { Request, Response, NextFunction } from 'express'
import { hasContactInfo } from '../shared/utils/contact-guard'
import { ValidationError } from '../shared/errors/http-errors'

export function contactGuardMiddleware(req: Request, res: Response, next: NextFunction) {
  const content: string = req.body?.content ?? ''
  if (hasContactInfo(content)) {
    throw new ValidationError('Sharing contact information is not allowed in chat.')
  }
  next()
}
```

---

## Feature: Chat

Handles server-side message insertion with contact-info enforcement.

**Endpoints:**
- `POST /api/chat/message` — send a message (contact-guard applied)

```typescript
// features/chat/chat.schema.ts
import { z } from 'zod'

export const sendMessageSchema = z.object({
  conversation_id: z.string().uuid(),
  content: z.string().min(1).max(5000),
})
```

```typescript
// features/chat/chat.service.ts
export class ChatService {
  async sendMessage(params: {
    conversationId: string
    senderId: string
    content: string
  }) {
    const supabase = createSupabaseAdminClient()

    // Verify sender is a participant in the conversation
    const { data: participant } = await supabase
      .from(Tables.conversationParticipants)
      .select('id')
      .eq('conversation_id', params.conversationId)
      .eq('user_id', params.senderId)
      .single()

    if (!participant) throw new ForbiddenError('You are not a participant in this conversation')

    const { data, error } = await supabase
      .from(Tables.messages)
      .insert({
        conversation_id: params.conversationId,
        sender_id: params.senderId,
        content: params.content,
      })
      .select()
      .single()

    if (error) throw new AppError(error.message)
    return data
  }
}
```

---

## Feature: Safe Trading

Handles state transitions and group chat upgrades. Called by both the Flutter app and admin dashboard.

**Endpoints:**
- `POST /api/safe-trading/request` — buyer initiates (auth required)
- `POST /api/safe-trading/:id/accept` — admin accepts (admin auth required)
- `POST /api/safe-trading/:id/reject` — admin rejects (admin auth required)
- `POST /api/safe-trading/:id/verify-payment` — admin marks payment verified
- `POST /api/safe-trading/:id/verify-delivery` — admin marks delivery verified
- `POST /api/safe-trading/:id/complete` — admin marks completed
- `POST /api/safe-trading/:id/dispute` — buyer or seller raises dispute

```typescript
// features/safe-trading/safe-trading.service.ts
export class SafeTradingService {
  async acceptRequest(requestId: string, adminId: string) {
    const supabase = createSupabaseAdminClient()

    const { data: request } = await supabase
      .from(Tables.safeTradingRequests)
      .select('id, conversation_id, buyer_id, seller_id, status')
      .eq('id', requestId)
      .single()

    if (!request) throw new NotFoundError('Safe trading request not found')
    if (request.status !== 'pending') throw new ConflictError(`Request is already ${request.status}`)

    // Atomic: update request + add admin to conversation + upgrade to group chat
    const [_, participantResult, __] = await Promise.all([
      supabase
        .from(Tables.safeTradingRequests)
        .update({ status: 'accepted', admin_id: adminId })
        .eq('id', requestId),

      supabase
        .from(Tables.conversationParticipants)
        .upsert({
          conversation_id: request.conversation_id,
          user_id: adminId,
          role: 'admin',
        }, { onConflict: 'conversation_id,user_id' }),

      supabase
        .from(Tables.conversations)
        .update({ is_group_chat: true })
        .eq('id', request.conversation_id),
    ])

    // Send push notification to buyer and seller
    await notificationsService.notifyMany(
      [request.buyer_id, request.seller_id],
      {
        title: 'Safe Trading Accepted',
        body: 'An admin has joined your conversation to assist with this trade.',
      }
    )

    return { success: true }
  }

  async transitionStatus(
    requestId: string,
    newStatus: string,
    adminId: string,
    timestampField?: string,
  ) {
    const supabase = createSupabaseAdminClient()
    const update: Record<string, unknown> = { status: newStatus }
    if (timestampField) update[timestampField] = new Date().toISOString()

    const { error } = await supabase
      .from(Tables.safeTradingRequests)
      .update(update)
      .eq('id', requestId)

    if (error) throw new AppError(error.message)
  }
}
```

```typescript
// features/safe-trading/safe-trading.router.ts
import { Router } from 'express'
import { authMiddleware } from '../../middleware/auth.middleware'
import { adminMiddleware } from '../../middleware/admin.middleware'
import { asyncHandler } from '../../shared/utils/async-handler'
import { SafeTradingController } from './safe-trading.controller'

const controller = new SafeTradingController()
export const safeTradingRouter = Router()

// Buyer initiates — any authenticated user
safeTradingRouter.post('/request', authMiddleware, asyncHandler(controller.createRequest))

// All state transitions — admin only
safeTradingRouter.post('/:id/accept',          authMiddleware, adminMiddleware, asyncHandler(controller.accept))
safeTradingRouter.post('/:id/reject',          authMiddleware, adminMiddleware, asyncHandler(controller.reject))
safeTradingRouter.post('/:id/verify-payment',  authMiddleware, adminMiddleware, asyncHandler(controller.verifyPayment))
safeTradingRouter.post('/:id/verify-delivery', authMiddleware, adminMiddleware, asyncHandler(controller.verifyDelivery))
safeTradingRouter.post('/:id/complete',        authMiddleware, adminMiddleware, asyncHandler(controller.complete))

// Dispute — buyer or seller (verified in service)
safeTradingRouter.post('/:id/dispute', authMiddleware, asyncHandler(controller.dispute))
```

---

## Feature: Search

Proxies device search queries to Elasticsearch.

**Endpoint:** `GET /api/search/devices?q=&brand=&minPrice=&maxPrice=&ram=&storage=&condition=&sort=&page=&limit=`

```typescript
// features/search/search.service.ts
import { elasticsearch } from '../../config/elasticsearch'

export class SearchService {
  async searchDevices(params: {
    q?: string
    brand?: string
    categoryId?: string
    conditionId?: string
    minPrice?: number
    maxPrice?: number
    ram?: string
    storage?: string
    processor?: string
    sort?: 'price_asc' | 'price_desc' | 'newest' | 'relevance'
    page?: number
    limit?: number
  }) {
    const { q, brand, minPrice, maxPrice, ram, storage, processor, sort = 'relevance', page = 1, limit = 20 } = params
    const from = (page - 1) * limit

    const must: object[] = [{ term: { status: 'active' } }]
    const filter: object[] = []

    if (q) must.push({ multi_match: { query: q, fields: ['title^3', 'description', 'brand', 'model'], fuzziness: 'AUTO' } })
    if (brand) filter.push({ term: { 'brand.keyword': brand } })
    if (minPrice || maxPrice) filter.push({ range: { price: { gte: minPrice, lte: maxPrice } } })
    if (ram) filter.push({ term: { 'specifications.ram.keyword': ram } })
    if (storage) filter.push({ term: { 'specifications.storage.keyword': storage } })
    if (processor) filter.push({ match: { 'specifications.processor': processor } })

    const sortClause = sort === 'price_asc'  ? [{ price: 'asc' }]
                     : sort === 'price_desc' ? [{ price: 'desc' }]
                     : sort === 'newest'     ? [{ created_at: 'desc' }]
                     : ['_score']

    const result = await elasticsearch.search({
      index: 'devices',
      body: { from, size: limit, query: { bool: { must, filter } }, sort: sortClause },
    })

    return {
      hits: result.hits.hits.map(h => h._source),
      total: (result.hits.total as { value: number }).value,
      page,
      limit,
    }
  }
}
```

---

## Feature: Elasticsearch Sync

Receives Supabase Database Webhooks (via pg_net or Supabase webhooks) when devices are created, updated, or deleted, and keeps the Elasticsearch index in sync.

**Endpoint:** `POST /api/sync/devices` (secured with a shared secret header, not user JWT)

```typescript
// features/sync/sync.router.ts
// Verify X-Sync-Secret header matches env.SYNC_SECRET
export const syncRouter = Router()
syncRouter.post('/devices', verifySyncSecret, asyncHandler(syncController.syncDevice))
```

```typescript
// features/sync/sync.service.ts
export class SyncService {
  async syncDevice(event: { type: 'INSERT' | 'UPDATE' | 'DELETE'; record: Record<string, unknown>; old_record?: Record<string, unknown> }) {
    const { type, record } = event

    if (type === 'DELETE') {
      await elasticsearch.delete({ index: 'devices', id: record.id as string }).catch(() => {})
      return
    }

    // Fetch full device data (with joins) from Supabase for indexing
    const supabase = createSupabaseAdminClient()
    const { data: device } = await supabase
      .from(Tables.devices)
      .select('*, brands(*), categories(*), conditions(*)')
      .eq('id', record.id as string)
      .single()

    if (!device) return

    await elasticsearch.index({
      index: 'devices',
      id: device.id,
      document: {
        id: device.id,
        title: device.title,
        description: device.description,
        brand: (device.brands as { name: string })?.name,
        model: device.model,
        year: device.year,
        price: device.price,
        status: device.status,
        condition: (device.conditions as { name: string })?.name,
        specifications: device.specifications,
        features: device.features,
        created_at: device.created_at,
      },
    })
  }
}
```

---

## Feature: Push Notifications

```typescript
// features/notifications/notifications.service.ts
import { firebaseAdmin } from '../../config/firebase'

export class NotificationsService {
  async notify(userId: string, payload: { title: string; body: string; data?: Record<string, string> }) {
    const supabase = createSupabaseAdminClient()

    // Fetch the user's FCM token (stored in users table)
    const { data: user } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .eq('id', userId)
      .single()

    if (!user?.fcm_token) return  // User has no registered device — skip silently

    await firebaseAdmin.messaging().send({
      token: user.fcm_token,
      notification: { title: payload.title, body: payload.body },
      data: payload.data,
    })
  }

  async notifyMany(userIds: string[], payload: { title: string; body: string }) {
    await Promise.allSettled(userIds.map(id => this.notify(id, payload)))
  }
}

export const notificationsService = new NotificationsService()
```

> Add `fcm_token text` column to the `public.users` table. Flutter app updates this on login via a direct Supabase call.

---

## Feature: Payment Webhooks

```typescript
// features/payments/payments.router.ts
// Raw body required for Stripe signature verification — registered BEFORE express.json() in app.ts
paymentsRouter.post('/webhook', asyncHandler(paymentsController.stripeWebhook))
```

```typescript
// features/payments/payments.service.ts
import Stripe from 'stripe'
import { stripe } from '../../config/stripe'
import { env } from '../../config/env'

export class PaymentsService {
  async handleStripeWebhook(rawBody: Buffer, signature: string) {
    let event: Stripe.Event
    try {
      event = stripe.webhooks.constructEvent(rawBody, signature, env.STRIPE_WEBHOOK_SECRET)
    } catch {
      throw new ValidationError('Invalid Stripe webhook signature')
    }

    switch (event.type) {
      case 'payment_intent.succeeded':
        await this.handlePaymentSucceeded(event.data.object as Stripe.PaymentIntent)
        break
      case 'payment_intent.payment_failed':
        await this.handlePaymentFailed(event.data.object as Stripe.PaymentIntent)
        break
      // Add more event types as needed
    }
  }

  private async handlePaymentSucceeded(intent: Stripe.PaymentIntent) {
    const { safe_trading_request_id } = intent.metadata
    if (!safe_trading_request_id) return

    const supabase = createSupabaseAdminClient()
    await supabase
      .from(Tables.safeTradingRequests)
      .update({ status: 'payment_verified', payment_verified_at: new Date().toISOString() })
      .eq('id', safe_trading_request_id)
  }
}
```

---

## Rate Limiting

Redis-backed rate limiter applied globally. Stricter limits on AI Agent endpoints.

```typescript
// middleware/rate-limit.middleware.ts
import { redis } from '../config/redis'
import type { Request, Response, NextFunction } from 'express'
import { AppError } from '../shared/errors/app-error'

export async function rateLimitMiddleware(req: Request, res: Response, next: NextFunction) {
  const ip = req.ip ?? 'unknown'
  const key = `rate:${ip}`
  const limit = 200
  const window = 60  // seconds

  const current = await redis.incr(key)
  if (current === 1) await redis.expire(key, window)
  if (current > limit) throw new AppError('Too many requests', 429, 'RATE_LIMITED')

  res.setHeader('X-RateLimit-Limit', limit)
  res.setHeader('X-RateLimit-Remaining', Math.max(0, limit - current))
  next()
}
```

---

## API Response Format

All responses follow a consistent shape:

```typescript
// Success
{ "data": { ... } }

// Success — list
{ "data": [...], "meta": { "total": 100, "page": 1, "limit": 20 } }

// Error
{ "error": "Human-readable message", "code": "ERROR_CODE" }

// Validation error
{ "error": "Validation failed", "details": { "fieldErrors": { ... } } }
```

---

## Testing

Use the Bun test runner. Test files sit next to the code they test with `.test.ts` suffix.

```bash
bun test                              # Run all tests
bun test --watch                      # Watch mode
bun test src/features/ai-agent/       # Run specific folder
bun test --coverage                   # Coverage report
```

Structure:

```typescript
// features/safe-trading/safe-trading.service.test.ts
import { describe, it, expect, mock, beforeEach } from 'bun:test'
import { SafeTradingService } from './safe-trading.service'

describe('SafeTradingService', () => {
  it('should throw ConflictError if request is not pending', async () => {
    // Mock supabase to return a non-pending request
    // Assert ConflictError is thrown
  })

  it('should add admin as conversation participant on accept', async () => {
    // Verify conversation_participants insert is called with role=admin
  })
})
```

---

## Logging

Use Pino for structured JSON logging. Never use `console.log`.

```typescript
// shared/utils/logger.ts
import pino from 'pino'
import { env } from '../../config/env'

export const logger = pino({
  level: env.NODE_ENV === 'production' ? 'info' : 'debug',
  transport: env.NODE_ENV !== 'production'
    ? { target: 'pino-pretty', options: { colorize: true } }
    : undefined,
})
```

---

## Coding Conventions

- **TypeScript strict mode** — `noImplicitAny`, `strictNullChecks`, `exactOptionalPropertyTypes` all on
- **No `any`** — use `unknown` and narrow with type guards
- **Services hold business logic** — controllers only extract params and call services
- **Controllers never touch DB directly** — all DB access goes through services
- **Always use `asyncHandler`** — never write bare `try/catch` in route handlers
- **Always use `Tables.*` constants** — never hardcode table name strings
- **Validate all inputs with Zod** — at the route level before hitting the controller
- **No `console.log`** — use `logger.info`, `logger.error`, `logger.debug`
- **One file per concern** — router, controller, service, schema are always separate files
- **`import type`** for type-only imports

---

## Scripts (`package.json`)

```json
{
  "scripts": {
    "dev": "bun --hot src/index.ts",
    "start": "bun src/index.ts",
    "test": "bun test",
    "test:watch": "bun test --watch",
    "test:coverage": "bun test --coverage",
    "typecheck": "tsc --noEmit",
    "lint": "eslint src --ext .ts"
  }
}
```

---

## Key Packages

```json
{
  "dependencies": {
    "express": "^4.x.x",
    "@types/express": "^4.x.x",
    "@supabase/supabase-js": "^2.x.x",
    "@anthropic-ai/sdk": "latest",
    "@elastic/elasticsearch": "^8.x.x",
    "ioredis": "^5.x.x",
    "firebase-admin": "^12.x.x",
    "stripe": "^16.x.x",
    "zod": "^3.x.x",
    "pino": "^9.x.x",
    "pino-pretty": "^11.x.x",
    "helmet": "^7.x.x",
    "cors": "^2.x.x",
    "@types/cors": "^2.x.x",
    "jsonwebtoken": "^9.x.x",
    "@types/jsonwebtoken": "^9.x.x"
  }
}
```

---

## Git Conventions

- Branch naming: `feature/<n>`, `fix/<n>`, `chore/<n>`
- Commit format: `feat: add safe trading accept endpoint`, `fix: contact guard regex false positive on prices`
- Never commit `.env`
- Never commit `node_modules/` or Bun's `.bun/` cache

---

## What This Backend Handles (and Nothing Else)

| Responsibility | Endpoint(s) |
|---|---|
| AI Agent (Claude API) | `POST /api/ai-agent/message` |
| Server-side contact-info scanning | Via `contactGuardMiddleware` on chat routes |
| Safe trading state transitions | `POST /api/safe-trading/:id/*` |
| Admin joins group chat | Triggered inside `acceptRequest` service method |
| Elasticsearch device search | `GET /api/search/devices` |
| Elasticsearch sync (from Supabase webhooks) | `POST /api/sync/devices` |
| Stripe payment webhooks | `POST /api/payments/webhook` |
| Push notifications (FCM) | Called internally by services — no public endpoint |

**This backend does NOT handle:**
- User auth (handled by Supabase Auth directly)
- Device CRUD (handled by Flutter/admin → Supabase direct)
- File uploads (handled by Flutter → Supabase Storage direct)
- Real-time chat delivery (handled by Supabase Realtime directly)
