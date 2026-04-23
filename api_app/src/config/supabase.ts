import { createClient } from '@supabase/supabase-js'
import { env } from './env'
import type { Database } from '../types/database.types'

// Service role client — bypasses RLS. Server-side only. Never expose to clients.
export function createSupabaseAdminClient() {
  return createClient<Database>(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, {
    auth: { autoRefreshToken: false, persistSession: false },
  })
}
