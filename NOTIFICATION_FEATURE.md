# Notification System

> Single `notifications` table handles both **event** and **news** notifications.
> Event notifications: `key + params` — rendered client-side via templates (EN/MY).
> News notifications: `title + body` — single language, written by admin.

---

## Two Notification Types

| | Event | News |
|---|---|---|
| `type` | `'event'` | `'news'` |
| `key` | `'device.approved'` | `null` |
| Content | Template-based (EN + MY rendered on client) | Free-form single language (admin writes) |
| Triggered by | System/user action | Admin manually |
| Recipients | Specific user(s) | All users or segment |
| Action | Deep link inside app | External URL, deep link, or none |

---

## How It Works

```
── EVENT ──────────────────────────────────────────────────────────
api_app inserts: { type: 'event', key: 'device.approved', params: { title: 'iPhone 14' } }
FCM data payload: { notification_type: 'event', key, params }

Flutter receives FCM
    → reads key + params
    → looks up NotificationTemplates.of(langCode)[key]
    → renders localized title + body
    → shows push notification + stores in notification center

── NEWS ───────────────────────────────────────────────────────────
Admin creates news in admin_app
    → { title: 'Big Sale!', body: 'Up to 50% off', action_url: 'https://...' }
    → saved as draft in news_notifications table

Admin clicks Send
    → api_app inserts one notifications row per user
      { type: 'news', key: null, params: { title, body, action_type, action_url } }
    → sends FCM multicast with title + body + action in data payload

Flutter receives FCM
    → reads notification_type = 'news'
    → reads title + body directly from data (no template lookup)
    → on tap: opens external URL or navigates deep link
```

---

## Database Schema

### notifications (unified table)

```sql
create table public.notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.users(id) on delete cascade,
  type       text not null default 'event',  -- 'event' | 'news'
  key        text,          -- event: 'device.approved' | news: null
  params     jsonb not null default '{}',
  -- event params: template variables   e.g. { "title": "iPhone 14" }
  -- news params:  display content      e.g. { "title": "Big Sale!", "body": "...",
  --                                           "action_type": "external_url",
  --                                           "action_url": "https://..." }
  is_read    boolean default false,
  created_at timestamptz default now()
);

create index notifications_user_id_idx
  on public.notifications(user_id, created_at desc);

create index notifications_unread_idx
  on public.notifications(user_id, is_read)
  where is_read = false;

-- RLS
alter table public.notifications enable row level security;

create policy "Users read own notifications"
  on public.notifications for select
  using (auth.uid() = user_id);

create policy "Users update own notifications"
  on public.notifications for update
  using (auth.uid() = user_id);
```

### news_notifications (admin-authored broadcasts)

```sql
-- Stores the admin-authored broadcast definition
-- Per-user rows go into the unified notifications table on send
create table public.news_notifications (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,                 -- single language (admin writes)
  body        text not null,                 -- single language (admin writes)
  action_type text not null default 'none',  -- 'none' | 'external_url' | 'deep_link'
  action_url  text,                          -- https://... or /devices/uuid
  target      text not null default 'all',   -- 'all' | 'buyers' | 'sellers'
  status      text not null default 'draft', -- 'draft' | 'sent'
  sent_at     timestamptz,
  created_by  uuid references public.users(id),
  created_at  timestamptz default now()
);

-- RLS
alter table public.news_notifications enable row level security;

create policy "Public read sent news"
  on public.news_notifications for select
  using (status = 'sent');

create policy "Admin manage news"
  on public.news_notifications for all
  using (auth.jwt() ->> 'role' = 'admin');
```

---

## params shape in notifications table

```
-- Event notification
{
  type:   'event',
  key:    'device.approved',
  params: { "title": "iPhone 14 Pro" }
}

-- News notification
{
  type:   'news',
  key:    null,
  params: {
    "news_id":     "uuid",
    "title":       "Big Sale This Weekend!",
    "body":        "Up to 50% off all devices.",
    "action_type": "external_url",
    "action_url":  "https://trustfone.com/sale"
  }
}
```

---

## Notification Keys

All event keys follow `{domain}.{event}`:

```
account.welcome
account.password_changed

device.submitted
device.approved
device.rejected
device.sold
device.expiring

chat.new_message
chat.first_buyer_message
chat.no_reply_reminder

safe_trading.requested
safe_trading.accepted
safe_trading.rejected
safe_trading.admin_joined
safe_trading.payment_verified
safe_trading.delivery_verified
safe_trading.completed
safe_trading.dispute_raised
safe_trading.dispute_resolved

rating.new_rating
rating.rate_reminder
```

---

## Tables Constants

```typescript
// shared/supabase/tables.ts
export const Tables = {
  // ... existing tables ...
  notifications:     'notifications',
  newsNotifications: 'news_notifications',
} as const
```

---

## api_app — Unified Notification Service

```typescript
// features/notifications/notifications.service.ts
import { firebaseAdmin }             from '../../config/firebase'
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables }                    from '../../shared/supabase/tables'
import { logger }                    from '../../shared/utils/logger'

// ─── Event notification params ────────────────────────────────────────────────
interface SendEventParams {
  userId:  string
  key:     string
  params?: Record<string, string>  // template variables
  data?:   Record<string, string>  // deep link payload: device_id, conversation_id, etc.
}

// ─── News notification params ─────────────────────────────────────────────────
interface SendNewsParams {
  userIds:    string[]
  newsId:     string
  title:      string                             // single language — admin writes
  body:       string
  actionType: 'none' | 'external_url' | 'deep_link'
  actionUrl?: string
}

export class NotificationsService {

  // ─── Send event notification to one user ──────────────────────────────────
  async send(params: SendEventParams): Promise<void> {
    const { userId, key, params: templateParams = {}, data = {} } = params
    const supabase = createSupabaseAdminClient()

    const { data: user } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .eq('id', userId)
      .single()

    // Insert into unified notifications table
    await supabase.from(Tables.notifications).insert({
      user_id: userId,
      type:    'event',
      key,
      params:  templateParams,
    })

    if (!user?.fcm_token) {
      logger.debug(`No FCM token for user ${userId}`)
      return
    }

    try {
      await firebaseAdmin.messaging().send({
        token: user.fcm_token,
        // No notification.title/body — Flutter renders from key + params
        data: {
          notification_type: 'event',
          key,
          params: JSON.stringify(templateParams),  // FCM data values must be strings
          ...data,
        },
        android: { priority: 'high' },
        apns: {
          payload: { aps: { sound: 'default', badge: 1, 'content-available': 1 } },
        },
      })
    } catch (err) {
      logger.error({ err, userId, key }, 'FCM event send failed')
    }
  }

  // ─── Send event notification to multiple users ────────────────────────────
  async sendToMany(
    userIds: string[],
    params:  Omit<SendEventParams, 'userId'>,
  ): Promise<void> {
    await Promise.allSettled(
      userIds.map(userId => this.send({ userId, ...params }))
    )
  }

  // ─── Send news notification to multiple users ─────────────────────────────
  async sendNews(params: SendNewsParams): Promise<void> {
    const { userIds, newsId, title, body, actionType, actionUrl } = params
    const supabase = createSupabaseAdminClient()

    // Build params stored in the unified notifications table
    const newsParams: Record<string, string> = {
      news_id:     newsId,
      title,                    // single language — no _en/_my suffix
      body,
      action_type: actionType,
      action_url:  actionUrl ?? '',
    }

    // Insert one row per user into the unified notifications table
    await supabase.from(Tables.notifications).insert(
      userIds.map(userId => ({
        user_id: userId,
        type:    'news',
        key:     null,           // news has no template key
        params:  newsParams,
      }))
    )

    // Fetch FCM tokens for target users
    const { data: users } = await supabase
      .from(Tables.users)
      .select('fcm_token')
      .in('id', userIds)
      .not('fcm_token', 'is', null)

    const tokens = (users ?? []).map(u => u.fcm_token!).filter(Boolean)
    if (!tokens.length) return

    // FCM multicast in batches of 500
    const BATCH_SIZE = 500
    for (let i = 0; i < tokens.length; i += BATCH_SIZE) {
      const batch = tokens.slice(i, i + BATCH_SIZE)
      try {
        await firebaseAdmin.messaging().sendEachForMulticast({
          tokens: batch,
          data: {
            notification_type: 'news',
            news_id:           newsId,
            title,             // single language — Flutter reads directly
            body,
            action_type:       actionType,
            action_url:        actionUrl ?? '',
          },
          android: { priority: 'high' },
          apns: {
            payload: { aps: { sound: 'default', badge: 1, 'content-available': 1 } },
          },
        })
      } catch (err) {
        logger.error({ err, batchIndex: i }, 'FCM news batch failed')
      }
    }
  }
}

export const notificationsService = new NotificationsService()
```

---

## api_app — News Notification Service

```typescript
// features/news-notifications/news-notification.service.ts
export class NewsNotificationService {

  async create(dto: CreateNewsNotificationDto) {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.newsNotifications)
      .insert({
        title:       dto.title,
        body:        dto.body,
        action_type: dto.actionType,
        action_url:  dto.actionUrl ?? null,
        target:      dto.target,
        status:      'draft',
        created_by:  dto.createdBy,
      })
      .select()
      .single()

    if (error) throw new AppError(error.message)
    return data
  }

  async send(newsNotificationId: string): Promise<void> {
    const supabase = createSupabaseAdminClient()

    const { data: news } = await supabase
      .from(Tables.newsNotifications)
      .select('*')
      .eq('id', newsNotificationId)
      .single()

    if (!news)                  throw new NotFoundError('Not found')
    if (news.status === 'sent') throw new ConflictError('Already sent')

    // Fetch target user ids
    const { data: users } = await supabase
      .from(Tables.users)
      .select('id')
    // Add targeting filter when buyer/seller roles are implemented

    const userIds = (users ?? []).map((u: { id: string }) => u.id)

    // Use unified notifications service
    await notificationsService.sendNews({
      userIds,
      newsId:     news.id,
      title:      news.title,
      body:       news.body,
      actionType: news.action_type,
      actionUrl:  news.action_url,
    })

    await supabase
      .from(Tables.newsNotifications)
      .update({ status: 'sent', sent_at: new Date().toISOString() })
      .eq('id', newsNotificationId)
  }
}
```

---

## api_app — Zod Schemas

```typescript
// features/news-notifications/news-notification.schema.ts
import { z } from 'zod'

export const createNewsSchema = z.object({
  title:      z.string().min(1).max(100),
  body:       z.string().min(1).max(500),
  actionType: z.enum(['none', 'external_url', 'deep_link']).default('none'),
  actionUrl:  z.string().url().optional(),
  target:     z.enum(['all', 'buyers', 'sellers']).default('all'),
}).refine(
  (data) => data.actionType === 'none' || !!data.actionUrl,
  { message: 'actionUrl is required when actionType is not none' }
)
```

---

## api_app — Usage in Services

```typescript
// ── Event: device approved ────────────────────────────────────────────────────
await notificationsService.send({
  userId: device.seller_id,
  key:    'device.approved',
  params: { title: device.title },
  data:   { device_id: device.id },
})

// ── Event: new message ────────────────────────────────────────────────────────
await notificationsService.send({
  userId: recipientId,
  key:    'chat.new_message',
  params: {
    sender_name: senderName,
    preview:     message.content.substring(0, 60),
  },
  data: { conversation_id: message.conversation_id },
})

// ── Event: safe trading accepted — buyer + seller ─────────────────────────────
await notificationsService.sendToMany(
  [request.buyer_id, request.seller_id],
  {
    key:  'safe_trading.accepted',
    data: {
      conversation_id: request.conversation_id,
      safe_trading_id: request.id,
    },
  }
)

// ── Event: trade completed ────────────────────────────────────────────────────
await notificationsService.sendToMany(
  [request.buyer_id, request.seller_id],
  {
    key:    'safe_trading.completed',
    params: { title: device.title },
    data:   { safe_trading_id: request.id },
  }
)
```

---

## api_app — Trigger Map

```
Register              → account.welcome              → new user
Change password       → account.password_changed     → same user
─────────────────────────────────────────────────────────────────
Create device         → device.submitted             → seller
Approve device        → device.approved              → seller
Reject device         → device.rejected              → seller
Mark as sold          → device.sold                  → seller
[CRON] 3 days before  → device.expiring              → seller
─────────────────────────────────────────────────────────────────
Send 1st message      → chat.first_buyer_message     → seller
Send message          → chat.new_message             → other participants
[CRON] 24h no reply   → chat.no_reply_reminder       → buyer
─────────────────────────────────────────────────────────────────
Request safe trading  → safe_trading.requested       → seller + all admins
Accept request        → safe_trading.accepted        → buyer + seller
                      → safe_trading.admin_joined    → buyer + seller
Reject request        → safe_trading.rejected        → buyer
Verify payment        → safe_trading.payment_verified → buyer + seller
Verify delivery       → safe_trading.delivery_verified → buyer + seller
Complete trade        → safe_trading.completed       → buyer + seller
                      → rating.rate_reminder (5s)   → buyer + seller
Raise dispute         → safe_trading.dispute_raised  → other party + admins
Resolve dispute       → safe_trading.dispute_resolved → buyer + seller
─────────────────────────────────────────────────────────────────
Create rating         → rating.new_rating            → rated user
─────────────────────────────────────────────────────────────────
Admin sends news      → (news type)                  → all users / segment
```

---

## Flutter — Notification Templates (EN + MY)

```dart
// lib/core/notifications/notification_templates.dart
typedef TemplateBuilder = String Function(Map<String, String> p);

class NotificationTemplate {
  final TemplateBuilder title;
  final TemplateBuilder body;
  const NotificationTemplate({required this.title, required this.body});
}

class NotificationTemplates {
  static Map<String, NotificationTemplate> of(String langCode) {
    return langCode == 'my' ? _my : _en;
  }

  // ─── ENGLISH ───────────────────────────────────────────────────────────────
  static final _en = <String, NotificationTemplate>{

    'account.welcome': NotificationTemplate(
      title: (_) => 'Welcome to Trustfone! 👋',
      body:  (_) => 'Start buying or selling devices today.',
    ),
    'account.password_changed': NotificationTemplate(
      title: (_) => 'Password Changed',
      body:  (_) => 'Your password was changed. Contact support if this wasn\'t you.',
    ),

    'device.submitted': NotificationTemplate(
      title: (_) => 'Listing Under Review',
      body:  (p) => 'Your listing "${p['title']}" is under review.',
    ),
    'device.approved': NotificationTemplate(
      title: (_) => '🎉 Listing Approved!',
      body:  (p) => 'Your listing "${p['title']}" is now live.',
    ),
    'device.rejected': NotificationTemplate(
      title: (_) => 'Listing Not Approved',
      body:  (p) => 'Your listing "${p['title']}" was not approved. Tap to see reason.',
    ),
    'device.sold': NotificationTemplate(
      title: (_) => 'Device Sold! 🎊',
      body:  (p) => 'Your device "${p['title']}" has been marked as sold.',
    ),
    'device.expiring': NotificationTemplate(
      title: (_) => 'Listing Expiring Soon',
      body:  (p) => 'Your listing "${p['title']}" will expire in 3 days.',
    ),

    'chat.new_message': NotificationTemplate(
      title: (p) => p['sender_name'] ?? 'New Message',
      body:  (p) => p['preview'] ?? '',
    ),
    'chat.first_buyer_message': NotificationTemplate(
      title: (_) => 'New Interest in Your Listing',
      body:  (p) => '${p['buyer_name']} is interested in "${p['title']}".',
    ),
    'chat.no_reply_reminder': NotificationTemplate(
      title: (_) => 'Still Waiting for a Reply',
      body:  (p) => '${p['seller_name']} hasn\'t replied yet.',
    ),

    'safe_trading.requested': NotificationTemplate(
      title: (_) => 'Safe Trading Requested',
      body:  (p) => '${p['buyer_name']} requested Safe Trading for "${p['title']}".',
    ),
    'safe_trading.accepted': NotificationTemplate(
      title: (_) => '✅ Safe Trading Accepted',
      body:  (_) => 'An admin has joined your conversation to assist.',
    ),
    'safe_trading.rejected': NotificationTemplate(
      title: (_) => 'Safe Trading Declined',
      body:  (_) => 'Your Safe Trading request was declined.',
    ),
    'safe_trading.admin_joined': NotificationTemplate(
      title: (_) => 'Admin Joined Conversation',
      body:  (p) => 'Admin ${p['admin_name']} has joined to assist your trade.',
    ),
    'safe_trading.payment_verified': NotificationTemplate(
      title: (_) => '✅ Payment Verified',
      body:  (_) => 'Payment verified by admin. Proceed with delivery.',
    ),
    'safe_trading.delivery_verified': NotificationTemplate(
      title: (_) => '✅ Delivery Confirmed',
      body:  (_) => 'Delivery confirmed. Trade is now complete!',
    ),
    'safe_trading.completed': NotificationTemplate(
      title: (_) => '🎉 Trade Completed!',
      body:  (p) => 'Your trade for "${p['title']}" is complete.',
    ),
    'safe_trading.dispute_raised': NotificationTemplate(
      title: (_) => '⚠️ Dispute Raised',
      body:  (p) => 'A dispute was raised on "${p['title']}".',
    ),
    'safe_trading.dispute_resolved': NotificationTemplate(
      title: (_) => 'Dispute Resolved',
      body:  (_) => 'Your dispute has been resolved by admin.',
    ),

    'rating.new_rating': NotificationTemplate(
      title: (_) => 'New Rating Received ⭐',
      body:  (p) => '${p['rater_name']} gave you ${p['score']}★.',
    ),
    'rating.rate_reminder': NotificationTemplate(
      title: (_) => 'Rate Your Trade',
      body:  (p) => 'How was your experience with ${p['user_name']}?',
    ),
  };

  // ─── BURMESE ───────────────────────────────────────────────────────────────
  static final _my = <String, NotificationTemplate>{

    'account.welcome': NotificationTemplate(
      title: (_) => 'Trustfone မှ ကြိုဆိုပါသည်! 👋',
      body:  (_) => 'ယနေ့ပင် ဖုန်းများ ဝယ်ယူခြင်း သို့မဟုတ် ရောင်းချခြင်း စတင်ပါ။',
    ),
    'account.password_changed': NotificationTemplate(
      title: (_) => 'စကားဝှက် ပြောင်းလဲပြီး',
      body:  (_) => 'သင်၏ စကားဝှက် ပြောင်းလဲပြီးဖြစ်သည်။ သင်မဟုတ်ပါက ဆက်သွယ်ပါ။',
    ),

    'device.submitted': NotificationTemplate(
      title: (_) => 'စာရင်း စစ်ဆေးနေသည်',
      body:  (p) => '"${p['title']}" စာရင်းကို စစ်ဆေးနေသည်။',
    ),
    'device.approved': NotificationTemplate(
      title: (_) => '🎉 စာရင်း အတည်ပြုပြီး!',
      body:  (p) => '"${p['title']}" စာရင်းကို ယခု ကြော်ငြာပြီးဖြစ်သည်။',
    ),
    'device.rejected': NotificationTemplate(
      title: (_) => 'စာရင်း မအတည်မပြုနိုင်',
      body:  (p) => '"${p['title']}" စာရင်းကို မအတည်မပြုနိုင်ပါ။',
    ),
    'device.sold': NotificationTemplate(
      title: (_) => 'ဖုန်း ရောင်းပြီး! 🎊',
      body:  (p) => '"${p['title']}" ကို ရောင်းချပြီးဟု မှတ်သားပြီးဖြစ်သည်။',
    ),
    'device.expiring': NotificationTemplate(
      title: (_) => 'စာရင်း မကြာမီ သက်တမ်းကုန်မည်',
      body:  (p) => '"${p['title']}" သည် ၃ ရက်အတွင်း သက်တမ်းကုန်မည်။',
    ),

    'chat.new_message': NotificationTemplate(
      title: (p) => p['sender_name'] ?? 'မက်ဆေ့ချ် အသစ်',
      body:  (p) => p['preview'] ?? '',
    ),
    'chat.first_buyer_message': NotificationTemplate(
      title: (_) => 'သင်၏ စာရင်းကို စိတ်ဝင်စားသူ ရှိသည်',
      body:  (p) => '${p['buyer_name']} သည် "${p['title']}" ကို စိတ်ဝင်စားသည်။',
    ),
    'chat.no_reply_reminder': NotificationTemplate(
      title: (_) => 'ဖြေကြားချက် စောင့်နေဆဲ',
      body:  (p) => '${p['seller_name']} မှ မဖြေကြားသေးပါ။',
    ),

    'safe_trading.requested': NotificationTemplate(
      title: (_) => 'လုံခြုံသောကုန်သွယ်မှု တောင်းဆိုပြီး',
      body:  (p) => '${p['buyer_name']} မှ "${p['title']}" အတွက် တောင်းဆိုသည်။',
    ),
    'safe_trading.accepted': NotificationTemplate(
      title: (_) => '✅ လုံခြုံသောကုန်သွယ်မှု လက်ခံပြီး',
      body:  (_) => 'အက်ဒမင် တစ်ဦး သင်၏ ဆွေးနွေးပွဲသို့ ဝင်ရောက်ပြီးဖြစ်သည်။',
    ),
    'safe_trading.rejected': NotificationTemplate(
      title: (_) => 'လုံခြုံသောကုန်သွယ်မှု ငြင်းဆိုပြီး',
      body:  (_) => 'သင်၏ တောင်းဆိုမှုကို ငြင်းဆိုသည်။',
    ),
    'safe_trading.admin_joined': NotificationTemplate(
      title: (_) => 'အက်ဒမင် ဝင်ရောက်ပြီး',
      body:  (p) => 'အက်ဒမင် ${p['admin_name']} ကူညီရန် ဝင်ရောက်ပြီးဖြစ်သည်။',
    ),
    'safe_trading.payment_verified': NotificationTemplate(
      title: (_) => '✅ ငွေပေးချေမှု အတည်ပြုပြီး',
      body:  (_) => 'ငွေပေးချေမှုကို အတည်ပြုပြီး။ ပစ္စည်းပို့ဆောင်ပါ။',
    ),
    'safe_trading.delivery_verified': NotificationTemplate(
      title: (_) => '✅ ပို့ဆောင်မှု အတည်ပြုပြီး',
      body:  (_) => 'ပို့ဆောင်မှု အတည်ပြုပြီး။ ကုန်သွယ်မှု ပြီးစီးပြီ!',
    ),
    'safe_trading.completed': NotificationTemplate(
      title: (_) => '🎉 ကုန်သွယ်မှု ပြီးစီးပြီ!',
      body:  (p) => '"${p['title']}" ကုန်သွယ်မှု ပြီးစီးပြီ။',
    ),
    'safe_trading.dispute_raised': NotificationTemplate(
      title: (_) => '⚠️ အငြင်းပွားမှု တင်ပြပြီး',
      body:  (p) => '"${p['title']}" တွင် အငြင်းပွားမှု တင်ပြသည်။',
    ),
    'safe_trading.dispute_resolved': NotificationTemplate(
      title: (_) => 'အငြင်းပွားမှု ဖြေရှင်းပြီး',
      body:  (_) => 'သင်၏ အငြင်းပွားမှုကို အက်ဒမင်မှ ဖြေရှင်းပြီးဖြစ်သည်။',
    ),

    'rating.new_rating': NotificationTemplate(
      title: (_) => 'အဆင့်သတ်မှတ်ချက် အသစ် ⭐',
      body:  (p) => '${p['rater_name']} မှ ${p['score']}★ ပေးသည်။',
    ),
    'rating.rate_reminder': NotificationTemplate(
      title: (_) => 'ကုန်သွယ်မှုကို အဆင့်သတ်မှတ်ပေးပါ',
      body:  (p) => '${p['user_name']} နှင့် အတွေ့အကြုံ ဘယ်လိုရှိသလဲ?',
    ),
  };
}
```

---

## Flutter — Notification Model

```dart
// lib/features/notifications/domain/models/notification_model.dart
enum NotificationType { event, news }

class NotificationModel {
  final String              id;
  final String              userId;
  final NotificationType    type;
  final String?             key;     // event only — null for news
  final Map<String, String> params;
  final bool                isRead;
  final DateTime            createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    this.key,
    required this.params,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
    NotificationModel(
      id:        json['id']      as String,
      userId:    json['user_id'] as String,
      type:      json['type'] == 'news'
                   ? NotificationType.news
                   : NotificationType.event,
      key:       json['key']     as String?,
      params:    Map<String, String>.from(json['params'] as Map? ?? {}),
      isRead:    json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

  // ─── Localized title ───────────────────────────────────────────────────────
  String localizedTitle(String langCode) {
    if (type == NotificationType.news) {
      // News: read directly from params — single language, no lookup needed
      return params['title'] ?? '';
    }
    // Event: render via template
    if (key == null) return '';
    final template = NotificationTemplates.of(langCode)[key!];
    return template?.title(params) ?? key!;
  }

  // ─── Localized body ────────────────────────────────────────────────────────
  String localizedBody(String langCode) {
    if (type == NotificationType.news) {
      // News: read directly from params — single language, no lookup needed
      return params['body'] ?? '';
    }
    if (key == null) return '';
    final template = NotificationTemplates.of(langCode)[key!];
    return template?.body(params) ?? '';
  }

  // ─── News action helpers ───────────────────────────────────────────────────
  bool get hasAction =>
    type == NotificationType.news &&
    params['action_type'] != 'none' &&
    (params['action_url'] ?? '').isNotEmpty;

  String? get actionUrl  => params['action_url'];
  String? get actionType => params['action_type'];
  String? get newsId     => params['news_id'];
}
```

---

## Flutter — FCM Handler

```dart
// lib/core/notifications/fcm_handler.dart
import 'package:firebase_messaging/firebase_messaging.dart';

class FcmHandler {
  static Future<void> init() async {
    await FirebaseMessaging.instance.requestPermission();

    // Save token on first launch and on refresh
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) await _saveToken(token);
    FirebaseMessaging.instance.onTokenRefresh.listen(_saveToken);

    // Handlers
    FirebaseMessaging.onMessage.listen(_handleForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _handleTap(initial);
  }

  static Future<void> _saveToken(String token) async {
    await Supabase.instance.client
      .from('users')
      .update({'fcm_token': token})
      .eq('id', Supabase.instance.client.auth.currentUser!.id);
  }

  // App is open — show in-app banner
  static void _handleForeground(RemoteMessage message) {
    final notifType = message.data['notification_type'];
    final langCode  = _getCurrentLangCode();

    final String title;
    final String body;

    if (notifType == 'news') {
      // News: read title + body directly — single language
      title = message.data['title'] ?? '';
      body  = message.data['body']  ?? '';
    } else {
      // Event: render via template
      final key      = message.data['key'] as String? ?? '';
      final params   = _parseParams(message.data['params']);
      final template = NotificationTemplates.of(langCode)[key];
      title = template?.title(params) ?? key;
      body  = template?.body(params)  ?? '';
    }

    InAppNotificationBanner.show(title: title, body: body, data: message.data);
  }

  // User tapped notification
  static void _handleTap(RemoteMessage message) {
    final notifType = message.data['notification_type'];
    final context   = navigatorKey.currentContext!;

    if (notifType == 'news') {
      final actionType = message.data['action_type'] as String?;
      final actionUrl  = message.data['action_url']  as String?;
      final newsId     = message.data['news_id']     as String?;

      switch (actionType) {
        case 'external_url':
          if (actionUrl?.isNotEmpty == true) {
            launchUrl(Uri.parse(actionUrl!),
              mode: LaunchMode.externalApplication);
          }
        case 'deep_link':
          if (actionUrl?.isNotEmpty == true) {
            context.push(actionUrl!);
          }
        default:
          // No action — open notification center
          context.push('/notifications');
      }
    } else {
      // Event: navigate via deep link map
      NotificationRouter.navigate(context, message.data);
    }
  }

  static Map<String, String> _parseParams(dynamic raw) {
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw as String) as Map;
      return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
    } catch (_) {
      return {};
    }
  }

  static String _getCurrentLangCode() {
    // Read from SharedPreferences or your locale provider
    return 'en'; // replace with actual locale read
  }
}
```

---

## Flutter — Notification Provider

```dart
// lib/features/notifications/domain/providers/notifications_provider.dart
@riverpod
class Notifications extends _$Notifications {

  @override
  Future<List<NotificationModel>> build() async {
    final supabase = ref.watch(supabaseClientProvider);
    final userId   = ref.watch(currentUserProvider)?.id;
    if (userId == null) return [];

    final response = await supabase
      .from('notifications')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .limit(50);

    return (response as List)
      .map((e) => NotificationModel.fromJson(e))
      .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    final supabase = ref.read(supabaseClientProvider);
    await supabase
      .from('notifications')
      .update({'is_read': true})
      .eq('id', notificationId);
    ref.invalidateSelf();
  }

  Future<void> markAllAsRead() async {
    final supabase = ref.read(supabaseClientProvider);
    final userId   = ref.read(currentUserProvider)?.id;
    if (userId == null) return;
    await supabase
      .from('notifications')
      .update({'is_read': true})
      .eq('user_id', userId)
      .eq('is_read', false);
    ref.invalidateSelf();
  }
}

// Unread count badge for nav bar
@riverpod
Future<int> unreadNotificationCount(UnreadNotificationCountRef ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final userId   = ref.watch(currentUserProvider)?.id;
  if (userId == null) return 0;

  final response = await supabase
    .from('notifications')
    .select('id')
    .eq('user_id', userId)
    .eq('is_read', false);

  return (response as List).length;
}
```

---

## Flutter — Notification Center Screen

```dart
// lib/features/notifications/presentation/screens/notifications_screen.dart
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale        = ref.watch(localeProvider);
    final langCode      = locale.languageCode;
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(langCode == 'my' ? 'အကြောင်းကြားချက်များ' : 'Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllAsRead(),
            child: Text(langCode == 'my' ? 'အားလုံး ဖတ်ပြီး' : 'Mark all read'),
          ),
        ],
      ),
      body: notifications.when(
        data: (list) => list.isEmpty
          ? Center(
              child: Text(
                langCode == 'my'
                  ? 'အကြောင်းကြားချက် မရှိသေးပါ'
                  : 'No notifications yet',
              ),
            )
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                final n = list[index];
                return NotificationTile(
                  notification: n,
                  langCode:     langCode,
                  onTap: () {
                    ref.read(notificationsProvider.notifier).markAsRead(n.id);

                    if (n.type == NotificationType.news && n.hasAction) {
                      if (n.actionType == 'external_url') {
                        launchUrl(Uri.parse(n.actionUrl!),
                          mode: LaunchMode.externalApplication);
                      } else if (n.actionType == 'deep_link') {
                        context.push(n.actionUrl!);
                      }
                    } else if (n.type == NotificationType.event) {
                      NotificationRouter.navigate(context, {
                        'key': n.key,
                        ...n.params,
                      });
                    }
                  },
                );
              },
            ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error:   (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
```

---

## Flutter — Notification Tile

```dart
// lib/features/notifications/presentation/widgets/notification_tile.dart
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final String            langCode;
  final VoidCallback      onTap;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.langCode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap:     onTap,
      tileColor: notification.isRead
        ? null
        : Theme.of(context).colorScheme.primary.withOpacity(0.05),
      leading:   _leadingIcon(),
      title: Text(
        notification.localizedTitle(langCode),
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.localizedBody(langCode),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
          // Show external link indicator for news with URL action
          if (notification.hasAction &&
              notification.actionType == 'external_url')
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(children: [
                const Icon(Icons.open_in_new, size: 11),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    notification.actionUrl ?? '',
                    style: const TextStyle(fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ),
        ],
      ),
      trailing: Text(
        _timeAgo(notification.createdAt, langCode),
        style: const TextStyle(fontSize: 11),
      ),
    );
  }

  Widget _leadingIcon() {
    if (notification.type == NotificationType.news) {
      return const CircleAvatar(
        child: Icon(Icons.campaign_outlined),
      );
    }
    final key = notification.key ?? '';
    if (key.startsWith('device'))        return const Icon(Icons.phone_android);
    if (key.startsWith('chat'))          return const Icon(Icons.chat_bubble_outline);
    if (key.startsWith('safe_trading'))  return const Icon(Icons.shield_outlined);
    if (key.startsWith('rating'))        return const Icon(Icons.star_outline);
    if (key.startsWith('account'))       return const Icon(Icons.person_outline);
    return const Icon(Icons.notifications_outlined);
  }

  String _timeAgo(DateTime dt, String lang) {
    final diff = DateTime.now().difference(dt);
    if (lang == 'my') {
      if (diff.inMinutes < 60) return '${diff.inMinutes} မိနစ်';
      if (diff.inHours   < 24) return '${diff.inHours} နာရီ';
      return '${diff.inDays} ရက်';
    }
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
```

---

## Flutter — Notification Deep Link Router

```dart
// lib/core/notifications/notification_router.dart
class NotificationRouter {
  static void navigate(BuildContext context, Map<String, dynamic> data) {
    final key = data['key'] as String?;

    switch (key) {
      case 'device.approved':
      case 'device.rejected':
      case 'device.sold':
      case 'device.expiring':
      case 'device.submitted':
        context.push('/devices/${data['device_id']}');

      case 'chat.new_message':
      case 'chat.first_buyer_message':
      case 'safe_trading.accepted':
      case 'safe_trading.admin_joined':
      case 'safe_trading.payment_verified':
      case 'safe_trading.delivery_verified':
        context.push('/chat/${data['conversation_id']}');

      case 'safe_trading.requested':
      case 'safe_trading.rejected':
      case 'safe_trading.completed':
      case 'safe_trading.dispute_raised':
      case 'safe_trading.dispute_resolved':
      case 'rating.rate_reminder':
        context.push('/safe-trading/${data['safe_trading_id']}');

      case 'rating.new_rating':
        context.push('/profile/${data['rater_id']}');

      default:
        context.push('/notifications');
    }
  }
}
```

---

## Admin Dashboard — News Notification Form

```typescript
// app/(dashboard)/news-notifications/new/page.tsx
// Form fields:
// - Title         (single text field — admin writes in one language)
// - Body          (single textarea)
// - Action Type   (select: None / External URL / Deep Link)
// - Action URL    (shown only when action type is not 'none')
// - Target        (select: All Users / Buyers / Sellers)
// - [Save Draft]  [Send Now]

// Server Action
export async function sendNewsNotification(id: string) {
  const response = await fetch(
    `${process.env.BACKEND_API_URL}/api/news-notifications/${id}/send`,
    {
      method:  'POST',
      headers: { Authorization: `Bearer ${await getAdminToken()}` },
    }
  )
  if (!response.ok) throw new Error('Send failed')
  revalidatePath('/news-notifications')
}
```

---

## Key Rules

| Rule | Detail |
|---|---|
| Single `notifications` table | Both event and news rows stored here |
| `type = 'event'` | Uses `key` + `params` — Flutter renders via templates |
| `type = 'news'` | `key` is null — `params` holds `title`, `body`, `action_*` directly |
| Event translation on client | `NotificationTemplates.of(langCode)[key]` — supports EN + MY |
| News is single language | Admin writes one title + body — no translation needed |
| FCM carries no `notification` block | Flutter builds display text from `data` payload only |
| `params` values are always strings | FCM data payload only supports string values |
| Add new event language | Add new map to `NotificationTemplates` — zero DB/API changes |
| News action opens browser | `launchUrl()` with `LaunchMode.externalApplication` |
