export type NewsNotificationStatus = 'draft' | 'sent'
export type NewsNotificationActionType = 'none' | 'external_url' | 'deep_link'
export type NewsNotificationTarget = 'all' | 'buyers' | 'sellers'

export interface NewsNotification {
  id: string
  title: string
  body: string
  action_type: NewsNotificationActionType
  action_url: string | null
  target: NewsNotificationTarget
  status: NewsNotificationStatus
  sent_at: string | null
  created_by: string | null
  created_at: string
}
