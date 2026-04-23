import { createSupabaseAdminClient } from '../../config/supabase'
import { UnauthorizedError } from '../../shared/errors/http-errors'

export class AuthService {
  async login(params: { email: string; password: string }) {
    const supabase = createSupabaseAdminClient()

    const { data, error } = await supabase.auth.signInWithPassword({
      email: params.email,
      password: params.password,
    })

    if (error || !data.session) {
      throw new UnauthorizedError('Invalid email or password')
    }

    return {
      auth_token: data.session.access_token,
      refresh_token: data.session.refresh_token,
      expires_at: data.session.expires_at,
      user: {
        id: data.user.id,
        email: data.user.email,
      },
    }
  }
}

export const authService = new AuthService()
