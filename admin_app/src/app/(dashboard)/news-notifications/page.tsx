import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import type { NewsNotification } from '@/types/news-notification.types'
import { NewsNotificationsManager } from './_components/news-notifications-manager'

export default async function NewsNotificationsPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.newsNotifications)
    .select(
      'id, title, body, action_type, action_url, target, status, sent_at, created_by, created_at',
    )
    .order('created_at', { ascending: false })
    .returns<NewsNotification[]>()

  if (error) {
    throw new Error(`Failed to load news notifications: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">
          News Notifications
        </h1>
        <p className="text-sm text-muted-foreground">
          Compose announcements and broadcasts. Drafts can be edited; sent
          notifications are read-only and delivered to every recipient.
        </p>
      </div>

      <NewsNotificationsManager initialData={data ?? []} />
    </div>
  )
}
