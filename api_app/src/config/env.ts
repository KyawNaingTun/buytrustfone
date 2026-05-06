import { z } from 'zod'

function boolFromStringDefault(defaultValue: 'true' | 'false') {
  return z
    .string()
    .default(defaultValue)
    .transform((v) => v.trim().toLowerCase() === 'true')
}

const envSchema = z
  .object({
    NODE_ENV: z
      .enum(['development', 'production', 'test'])
      .default('development'),
    PORT: z.string().default('3000'),

    // Supabase
    SUPABASE_URL: z.string().url(),
    SUPABASE_ANON_KEY: z.string(),
    SUPABASE_SERVICE_ROLE_KEY: z.string(),

    // Anthropic
    ANTHROPIC_API_KEY: z.string(),

    // OpenAI
    OPENAI_API_KEY: z.string(),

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

    // Supabase send-sms-hook (Standard Webhooks signing). The secret comes
    // from the Supabase dashboard with format `v1,whsec_<base64>`.
    SUPABASE_AUTH_SMS_HOOK_SECRET: z.string(),

    // SMSPoh — SMS gateway used for OTP delivery
    SMSPOH_API_KEY: z.string(),
    SMSPOH_API_SECRET: z.string(),
    SMSPOH_SENDER_ID: z.string(),

    // ---- CORS -----------------------------------------------------------
    //
    // Comma-separated list. Each entry is one of:
    //   *                          — allow any origin (dev only)
    //   https://admin.foo.com      — exact match (scheme + host + port)
    //   *.foo.com                  — any subdomain of foo.com (any scheme/port)
    //
    // Example: "https://admin.trustfone.app,*.trustfone.app,http://localhost:3001"
    CORS_ALLOWED_ORIGINS: z.string().optional(),

    // HTTP methods to allow on cross-origin requests.
    CORS_ALLOWED_METHODS: z
      .string()
      .default('GET,HEAD,POST,PUT,PATCH,DELETE,OPTIONS'),

    // Headers a cross-origin request is permitted to send. Default covers
    // every header the app actually reads (Authorization for JWTs,
    // X-Sync-Secret for the Supabase webhook, Accept-Language for i18n).
    CORS_ALLOWED_HEADERS: z
      .string()
      .default(
        'Accept,Accept-Language,Authorization,Content-Type,X-Sync-Secret',
      ),

    // Whether the browser is allowed to send cookies / Authorization on
    // cross-origin requests. Defaults to true (we use bearer JWTs).
    CORS_CREDENTIALS: boolFromStringDefault('true'),

    // Preflight (OPTIONS) cache duration in seconds. 86400 = 24h.
    CORS_MAX_AGE: z.coerce.number().int().min(0).default(86400),

    // Deprecated alias for CORS_ALLOWED_ORIGINS — read at boot for backward
    // compatibility, will be removed once existing deploys are migrated.
    ALLOWED_ORIGINS: z.string().optional(),

    // ---- Other ----------------------------------------------------------
    SYNC_SECRET: z.string(),
  })
  .superRefine((data, ctx) => {
    // In production we require an explicit origin list — defaulting to
    // "allow nothing" silently is a bigger footgun than failing to start.
    if (data.NODE_ENV === 'production') {
      const list = data.CORS_ALLOWED_ORIGINS ?? data.ALLOWED_ORIGINS ?? ''
      if (list.trim().length === 0) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['CORS_ALLOWED_ORIGINS'],
          message:
            'CORS_ALLOWED_ORIGINS is required in production. Set a comma-separated list of allowed origins.',
        })
      }
    }
  })

export const env = envSchema.parse(process.env)

export type Env = z.infer<typeof envSchema>
