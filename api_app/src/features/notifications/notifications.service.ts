import { firebaseAdmin } from '../../config/firebase'
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { logger } from '../../shared/utils/logger'

export interface SendEventParams {
  userId: string
  key: string
  params?: Record<string, string>
  data?: Record<string, string>
}

export type NewsActionType = 'none' | 'external_url' | 'deep_link'

export interface SendNewsParams {
  userIds: string[]
  newsId: string
  title: string
  body: string
  actionType: NewsActionType
  actionUrl?: string | null
}

const FCM_BATCH_SIZE = 500

export class NotificationsService {
  async send(params: SendEventParams): Promise<void> {
    const { userId, key, params: templateParams = {}, data = {} } = params
    const supabase = createSupabaseAdminClient()

    const { data: user } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .eq('id', userId)
      .single<{ fcm_token: string | null }>()

    const { error: insertErr } = await supabase
      .from(Tables.notifications)
      .insert({
        user_id: userId,
        type: 'event',
        key,
        params: templateParams,
      })

    if (insertErr) {
      logger.warn({ err: insertErr, userId, key }, 'notifications insert failed')
    }

    if (!user?.fcm_token) {
      logger.debug({ userId, key }, 'no fcm token; skipping push')
      return
    }

    try {
      await firebaseAdmin.messaging().send({
        token: user.fcm_token,
        data: {
          notification_type: 'event',
          key,
          params: JSON.stringify(templateParams),
          ...data,
        },
        android: { priority: 'high' },
        apns: {
          payload: {
            aps: { sound: 'default', badge: 1, 'content-available': 1 },
          },
        },
      })
    } catch (err) {
      logger.warn({ err, userId, key }, 'fcm event send failed')
    }
  }

  async sendToMany(
    userIds: string[],
    params: Omit<SendEventParams, 'userId'>,
  ): Promise<void> {
    await Promise.allSettled(
      userIds.map((userId) => this.send({ userId, ...params })),
    )
  }

  async sendNews(params: SendNewsParams): Promise<void> {
    const { userIds, newsId, title, body, actionType, actionUrl } = params
    if (userIds.length === 0) return

    const supabase = createSupabaseAdminClient()

    const newsParams: Record<string, string> = {
      news_id: newsId,
      title,
      body,
      action_type: actionType,
      action_url: actionUrl ?? '',
    }

    const { error: insertErr } = await supabase
      .from(Tables.notifications)
      .insert(
        userIds.map((userId) => ({
          user_id: userId,
          type: 'news' as const,
          key: null,
          params: newsParams,
        })),
      )

    if (insertErr) {
      logger.warn({ err: insertErr, newsId }, 'news notifications insert failed')
    }

    const { data: users } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .in('id', userIds)
      .not('fcm_token', 'is', null)

    const tokens = (users ?? [])
      .map((u: { fcm_token: string | null }) => u.fcm_token)
      .filter((t): t is string => Boolean(t))

    if (tokens.length === 0) return

    for (let i = 0; i < tokens.length; i += FCM_BATCH_SIZE) {
      const batch = tokens.slice(i, i + FCM_BATCH_SIZE)
      try {
        await firebaseAdmin.messaging().sendEachForMulticast({
          tokens: batch,
          data: {
            notification_type: 'news',
            news_id: newsId,
            title,
            body,
            action_type: actionType,
            action_url: actionUrl ?? '',
          },
          android: { priority: 'high' },
          apns: {
            payload: {
              aps: { sound: 'default', badge: 1, 'content-available': 1 },
            },
          },
        })
      } catch (err) {
        logger.warn(
          { err, newsId, batchIndex: i },
          'fcm news multicast failed',
        )
      }
    }
  }
}

export const notificationsService = new NotificationsService()
