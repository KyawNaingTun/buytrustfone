import { z } from 'zod'

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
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

  // Supabase send-sms-hook (Standard Webhooks signing). The secret comes from
  // the Supabase dashboard with format `v1,whsec_<base64>`.
  SUPABASE_AUTH_SMS_HOOK_SECRET: z.string(),

  // SMSPoh — SMS gateway used for OTP delivery
  SMSPOH_API_KEY: z.string(),
  SMSPOH_API_SECRET: z.string(),
  SMSPOH_SENDER_ID: z.string(),

  // Security
  ALLOWED_ORIGINS: z.string(),
  SYNC_SECRET: z.string(),
})

export const env = envSchema.parse(process.env)

export type Env = z.infer<typeof envSchema>
