import { createClient } from '@supabase/supabase-js'

/**
 * Server-only Supabase client that uses the service-role key. Bypasses RLS
 * entirely — only call this from Server Actions / Route Handlers AFTER the
 * caller has been verified as an admin via the regular session client.
 */
export function createSupabaseServiceClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY
  if (!url || !key) {
    throw new Error(
      'Missing NEXT_PUBLIC_SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY env var.',
    )
  }
  return createClient(url, key, {
    auth: { autoRefreshToken: false, persistSession: false },
  })
}
