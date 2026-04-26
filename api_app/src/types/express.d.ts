import type { User } from '@supabase/supabase-js'

declare global {
  namespace Express {
    interface Request {
      user?: User
      lang: string
      validatedQuery?: unknown
    }
  }
}

export {}
