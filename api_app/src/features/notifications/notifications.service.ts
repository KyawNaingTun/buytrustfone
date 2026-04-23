import { firebaseAdmin } from '../../config/firebase'
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { logger } from '../../shared/utils/logger'

export interface NotificationPayload {
  title: string
  body: string
  data?: Record<string, string>
}

export class NotificationsService {
  async notify(userId: string, payload: NotificationPayload) {
    const supabase = createSupabaseAdminClient()

    const { data: user } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .eq('id', userId)
      .single<{ fcm_token: string | null }>()

    if (!user?.fcm_token) return

    try {
      await firebaseAdmin.messaging().send({
        token: user.fcm_token,
        notification: { title: payload.title, body: payload.body },
        ...(payload.data ? { data: payload.data } : {}),
      })
    } catch (err) {
      logger.warn({ err, userId }, 'fcm send failed')
    }
  }

  async notifyMany(userIds: string[], payload: NotificationPayload) {
    await Promise.allSettled(userIds.map((id) => this.notify(id, payload)))
  }
}

export const notificationsService = new NotificationsService()
