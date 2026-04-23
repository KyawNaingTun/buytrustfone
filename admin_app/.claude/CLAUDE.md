# CLAUDE.md — Second-Hand Marketplace Admin Dashboard (Next.js)

> This file is the source of truth for Claude Code when working on this project.
> Read it fully before making any changes to the codebase.

---

## Project Overview

A standalone admin dashboard for managing the second-hand mobile phone marketplace. Built with Next.js (App Router) and shares the same Supabase backend as the Flutter mobile app. Admins manage devices, users, brands, categories, conditions, safe trading requests, and platform content from this web interface.

**This project is admin-only. No public-facing pages.**

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Next.js 15 (App Router) |
| Language | TypeScript (strict mode) |
| Styling | Tailwind CSS v4 |
| UI Components | shadcn/ui |
| Backend | Supabase (shared with Flutter app) |
| Auth | Supabase Auth (email only — no social login for admin) |
| Data fetching | Supabase JS SDK (server-side) + TanStack Query (client-side) |
| Tables | TanStack Table v8 |
| Forms | React Hook Form + Zod |
| Charts | Recharts |
| State | Zustand (lightweight global state) |
| Icons | Lucide React |
| Notifications | Sonner (toast) |
| HTTP (backend calls) | axios or fetch (for your custom backend API) |

---

## Project Structure

```
src/
├── app/
│   ├── layout.tsx                  # Root layout — font, providers, global styles
│   ├── page.tsx                    # Redirect to /dashboard
│   ├── (auth)/
│   │   └── login/
│   │       └── page.tsx            # Admin login page (email + password only)
│   └── (dashboard)/
│       ├── layout.tsx              # Dashboard shell: sidebar + topbar
│       ├── dashboard/
│       │   └── page.tsx            # Overview metrics, recent activity
│       ├── devices/
│       │   ├── page.tsx            # Device list — all statuses, filterable
│       │   ├── [id]/
│       │   │   └── page.tsx        # Device detail — approve/reject/edit/delete
│       │   └── _components/
│       │       ├── device-table.tsx
│       │       ├── device-filters.tsx
│       │       └── device-status-badge.tsx
│       ├── users/
│       │   ├── page.tsx            # User list
│       │   ├── [id]/
│       │   │   └── page.tsx        # User detail — profile, devices, ratings
│       │   └── _components/
│       ├── brands/
│       │   ├── page.tsx            # Brand management (CRUD)
│       │   └── _components/
│       ├── categories/
│       │   ├── page.tsx            # Category management (CRUD)
│       │   └── _components/
│       ├── conditions/
│       │   ├── page.tsx            # Condition management (CRUD)
│       │   └── _components/
│       ├── safe-trading/
│       │   ├── page.tsx            # Safe trading requests — all statuses
│       │   ├── [id]/
│       │   │   └── page.tsx        # Request detail — timeline, group chat, verification actions
│       │   └── _components/
│       │       ├── safe-trading-table.tsx
│       │       ├── safe-trading-status-badge.tsx
│       │       ├── group-chat-panel.tsx      # Embedded real-time group chat for admin
│       │       └── verification-actions.tsx
│       ├── ratings/
│       │   ├── page.tsx            # All ratings — flag/remove
│       │   └── _components/
│       └── settings/
│           └── page.tsx            # Admin account settings
├── components/
│   ├── ui/                         # shadcn/ui generated components (do not edit manually)
│   ├── layout/
│   │   ├── sidebar.tsx
│   │   ├── topbar.tsx
│   │   └── breadcrumb.tsx
│   └── shared/
│       ├── data-table.tsx          # Generic TanStack Table wrapper
│       ├── confirm-dialog.tsx      # Reusable confirm/delete modal
│       ├── status-badge.tsx        # Generic status pill
│       ├── image-preview.tsx       # Device image lightbox
│       └── page-header.tsx
├── lib/
│   ├── supabase/
│   │   ├── client.ts               # Browser Supabase client (for client components)
│   │   ├── server.ts               # Server Supabase client (for Server Components & Route Handlers)
│   │   └── middleware.ts           # Session refresh logic
│   ├── constants/
│   │   ├── tables.ts               # Supabase table name constants
│   │   └── routes.ts               # App route constants
│   ├── validations/
│   │   ├── device.schema.ts        # Zod schemas for device forms
│   │   ├── brand.schema.ts
│   │   ├── category.schema.ts
│   │   └── condition.schema.ts
│   └── utils/
│       ├── format.ts               # Date, currency, file size formatters
│       └── cn.ts                   # clsx + tailwind-merge helper
├── hooks/
│   ├── use-devices.ts              # TanStack Query hooks for devices
│   ├── use-users.ts
│   ├── use-brands.ts
│   └── use-safe-trading.ts
├── types/
│   ├── database.types.ts           # Auto-generated from Supabase (see below)
│   ├── device.types.ts
│   └── admin.types.ts
└── middleware.ts                   # Route protection — redirect to /login if not admin
```

> **`_components/` convention:** Route-specific components live in `_components/` inside their route folder. Shared/reusable components live in `src/components/`.

---

## Supabase Setup

### Two Clients — Always Use the Right One

```ts
// lib/supabase/server.ts — use in Server Components, Route Handlers, Server Actions
import { createServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'

export async function createSupabaseServerClient() {
  const cookieStore = await cookies()
  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll: () => cookieStore.getAll(),
        setAll: (cookiesToSet) => {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, options)
          )
        },
      },
    }
  )
}

// lib/supabase/client.ts — use in Client Components ('use client')
import { createBrowserClient } from '@supabase/ssr'

export function createSupabaseBrowserClient() {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  )
}
```

**Rule:** Server Components fetch data using the server client. Client Components that need live data use TanStack Query with the browser client. Never import the server client in a `'use client'` file.

### Session Middleware

```ts
// middleware.ts
import { createServerClient } from '@supabase/ssr'
import { NextResponse, type NextRequest } from 'next/server'

export async function middleware(request: NextRequest) {
  let supabaseResponse = NextResponse.next({ request })

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll: () => request.cookies.getAll(),
        setAll: (cookiesToSet) => {
          cookiesToSet.forEach(({ name, value }) =>
            request.cookies.set(name, value)
          )
          supabaseResponse = NextResponse.next({ request })
          cookiesToSet.forEach(({ name, value, options }) =>
            supabaseResponse.cookies.set(name, value, options)
          )
        },
      },
    }
  )

  const { data: { user } } = await supabase.auth.getUser()

  // Redirect unauthenticated users to login
  if (!user && !request.nextUrl.pathname.startsWith('/login')) {
    return NextResponse.redirect(new URL('/login', request.url))
  }

  // Redirect authenticated users away from login
  if (user && request.nextUrl.pathname.startsWith('/login')) {
    return NextResponse.redirect(new URL('/dashboard', request.url))
  }

  return supabaseResponse
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico).*)'],
}
```

### Admin Role Check

Admin access is enforced via a custom claim in the Supabase JWT. Check this in middleware and in sensitive Server Actions.

```ts
// Check admin claim server-side
const { data: { user } } = await supabase.auth.getUser()
const isAdmin = user?.app_metadata?.role === 'admin'
if (!isAdmin) return NextResponse.redirect(new URL('/login', request.url))
```

Set the `role: 'admin'` claim via a Supabase Edge Function or database trigger on the `auth.users` table for designated admin emails.

---

## Database Tables (Shared with Flutter App)

These are the canonical table names. Always import from `lib/constants/tables.ts`.

```ts
// lib/constants/tables.ts
export const Tables = {
  users: 'users',
  devices: 'devices',
  deviceImages: 'device_images',
  conversations: 'conversations',
  messages: 'messages',
  ratings: 'ratings',
  brands: 'brands',
  categories: 'categories',
  conditions: 'conditions',
  safeTradingRequests: 'safe_trading_requests',
  conversationParticipants: 'conversation_participants',
} as const
```

### Type Generation

Generate TypeScript types from your live Supabase schema. Run this whenever the schema changes:

```bash
npx supabase gen types typescript \
  --project-id YOUR_PROJECT_ID \
  --schema public \
  > src/types/database.types.ts
```

Always use generated types — never write manual DB type interfaces.

---

## Authentication

Admin login is **email + password only**. No social login.

```ts
// app/(auth)/login/page.tsx — Server Action for login
'use server'
async function loginAction(formData: FormData) {
  const supabase = await createSupabaseServerClient()
  const { error } = await supabase.auth.signInWithPassword({
    email: formData.get('email') as string,
    password: formData.get('password') as string,
  })
  if (error) return { error: error.message }
  redirect('/dashboard')
}
```

Session is managed via cookies (SSR-safe via `@supabase/ssr`). The middleware refreshes the session on every request.

---

## Data Fetching Strategy

| Scenario | Approach |
|---|---|
| Initial page data (SEO not needed) | Server Component + server Supabase client |
| Data that updates in real-time | TanStack Query + browser client |
| Mutations (create, update, delete) | Server Actions |
| Paginated tables | TanStack Query with `keepPreviousData` |
| Dashboard metrics | Server Component (pre-rendered) |

### Server Component Example

```tsx
// app/(dashboard)/devices/page.tsx
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { DeviceTable } from './_components/device-table'

export default async function DevicesPage() {
  const supabase = await createSupabaseServerClient()
  const { data: devices } = await supabase
    .from(Tables.devices)
    .select('*, brands(*), categories(*), conditions(*), device_images(*)')
    .order('created_at', { ascending: false })

  return <DeviceTable initialData={devices ?? []} />
}
```

### Server Action Example (Approve Device)

```ts
// app/(dashboard)/devices/[id]/actions.ts
'use server'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { revalidatePath } from 'next/cache'

export async function approveDevice(deviceId: string) {
  const supabase = await createSupabaseServerClient()

  // Verify admin role first
  const { data: { user } } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') {
    throw new Error('Unauthorized')
  }

  const { error } = await supabase
    .from(Tables.devices)
    .update({ status: 'active' })
    .eq('id', deviceId)

  if (error) throw new Error(error.message)
  revalidatePath('/devices')
  revalidatePath(`/devices/${deviceId}`)
}

export async function rejectDevice(deviceId: string, reason?: string) {
  const supabase = await createSupabaseServerClient()
  const { data: { user } } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') throw new Error('Unauthorized')

  await supabase
    .from(Tables.devices)
    .update({ status: 'rejected' })
    .eq('id', deviceId)

  revalidatePath('/devices')
}
```

---

## Key Admin Features

### Device Management (`/devices`)

- List all devices across all statuses: `pending`, `active`, `sold`, `rejected`
- Filter by: status, brand, category, condition, date range, seller
- Bulk actions: approve, reject, delete selected
- Per-device actions: approve, reject, edit fields, delete, view images
- Status badge colours: `pending` = amber, `active` = green, `sold` = blue, `rejected` = red

### User Management (`/users`)

- List all users with search by name/email
- View user profile: avatar, contact info (visible to admin only), city/country
- View user's devices and ratings
- Soft-delete / suspend user account

### Brand / Category / Condition Management

- Full CRUD with inline editing
- Brands: name + logo image upload to Supabase Storage
- Categories: name only (e.g. Smartphone, Tablet)
- Conditions: name only (e.g. New, Like New, Good, Fair, Poor)
- Prevent deletion if records are referenced by existing devices

### Safe Trading Management (`/safe-trading`)

- List all safe trading requests with status and assigned admin
- Status flow: `pending → accepted → payment_verified → delivery_verified → completed / disputed`
- On **Accept**: admin is automatically added to the buyer–seller conversation as a participant (`role = 'admin'`), upgrading it to a group chat. This is done via a Server Action that inserts into `conversation_participants` and updates `safe_trading_requests.admin_id`.
- **Embedded group chat panel** on the request detail page — admin can read and send messages in the 3-way group conversation without leaving the dashboard
- Admin can view payment and delivery evidence
- Admin can mark disputes as resolved

#### Accept Request — Server Action

```ts
// app/(dashboard)/safe-trading/[id]/actions.ts
'use server'
export async function acceptSafeTradingRequest(requestId: string) {
  const supabase = await createSupabaseServerClient()
  const { data: { user } } = await supabase.auth.getUser()
  if (user?.app_metadata?.role !== 'admin') throw new Error('Unauthorized')

  // Fetch the request to get conversation_id
  const { data: request } = await supabase
    .from(Tables.safeTradingRequests)
    .select('conversation_id, buyer_id, seller_id')
    .eq('id', requestId)
    .single()

  if (!request) throw new Error('Request not found')

  // 1. Update request status + assign admin
  await supabase
    .from(Tables.safeTradingRequests)
    .update({ status: 'accepted', admin_id: user.id })
    .eq('id', requestId)

  // 2. Add admin as participant in the conversation
  await supabase
    .from(Tables.conversationParticipants)
    .insert({ conversation_id: request.conversation_id, user_id: user.id, role: 'admin' })

  // 3. Mark conversation as group chat
  await supabase
    .from(Tables.conversations)
    .update({ is_group_chat: true })
    .eq('id', request.conversation_id)

  revalidatePath(`/safe-trading/${requestId}`)
}
```

#### Embedded Group Chat (Admin Dashboard)

The request detail page renders a `GroupChatPanel` client component that subscribes to Supabase Realtime for the conversation's messages. Admin can type and send messages directly from the dashboard.

```tsx
// app/(dashboard)/safe-trading/[id]/_components/group-chat-panel.tsx
'use client'
// Subscribes to: supabase.from('messages').on('INSERT').filter('conversation_id=eq.<id>')
// Renders messages with sender role badge: BUYER | SELLER | ADMIN
// Admin send: inserts message with sender_id = admin user id
```

### Ratings Management (`/ratings`)

- List all ratings with rater/ratee info
- Flag or delete inappropriate ratings

### Dashboard Overview (`/dashboard`)

Key metrics to show:
- Total devices (by status breakdown)
- Pending devices awaiting approval
- New users (last 7 days / 30 days)
- Active safe trading requests
- Recent activity feed (latest device submissions, new users)

Use Recharts for a simple devices-by-status bar chart and a new-devices-over-time line chart.

---

## Forms

Use React Hook Form + Zod for all forms.

```ts
// lib/validations/brand.schema.ts
import { z } from 'zod'

export const brandSchema = z.object({
  name: z.string().min(1, 'Brand name is required').max(100),
  logo_url: z.string().url().optional().or(z.literal('')),
})

export type BrandFormValues = z.infer<typeof brandSchema>
```

```tsx
// Example form usage
'use client'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { brandSchema, type BrandFormValues } from '@/lib/validations/brand.schema'

export function BrandForm({ onSubmit }: { onSubmit: (data: BrandFormValues) => void }) {
  const form = useForm<BrandFormValues>({
    resolver: zodResolver(brandSchema),
    defaultValues: { name: '', logo_url: '' },
  })
  // ...
}
```

---

## Data Table Pattern

Use the generic `DataTable` wrapper built on TanStack Table for all list views.

```tsx
// components/shared/data-table.tsx — accepts columns + data, handles sorting/pagination
// Usage in device-table.tsx:
const columns: ColumnDef<Device>[] = [
  { accessorKey: 'title', header: 'Title' },
  { accessorKey: 'status', header: 'Status', cell: ({ row }) => <StatusBadge status={row.original.status} /> },
  { accessorKey: 'price', header: 'Price', cell: ({ row }) => formatCurrency(row.original.price) },
  { id: 'actions', cell: ({ row }) => <DeviceActions device={row.original} /> },
]
```

---

## Image Handling

Device images are stored in Supabase Storage bucket `device-images`. Construct public URLs:

```ts
function getDeviceImageUrl(path: string): string {
  const supabase = createSupabaseBrowserClient()
  const { data } = supabase.storage.from('device-images').getPublicUrl(path)
  return data.publicUrl
}
```

Admin logo uploads (brands) go to the `avatars` bucket.

---

## Environment Variables

```bash
# .env.local
NEXT_PUBLIC_SUPABASE_URL=https://xxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...    # Only for server-side admin operations that bypass RLS
BACKEND_API_URL=https://api.yourapp.com
```

`SUPABASE_SERVICE_ROLE_KEY` bypasses RLS entirely. Use it **only** in Route Handlers or Server Actions for admin operations that RLS blocks (e.g. reading all users). Never expose it to the client.

---

## RLS Considerations

The Supabase RLS policies are set up for the Flutter app's regular users. Admin operations may be blocked by RLS. Two approaches:

1. **Preferred:** Use the anon key + verify `role === 'admin'` in the JWT claim. Write RLS policies that allow admins to read/write everything.
2. **Fallback:** Use `SUPABASE_SERVICE_ROLE_KEY` in server-side code only, bypassing RLS entirely for admin mutations.

Example RLS policy for admin access:
```sql
-- Allow admins to read all devices regardless of status
create policy "Admins can read all devices"
on public.devices for select
using (auth.jwt() ->> 'role' = 'admin');

-- Allow admins to update any device
create policy "Admins can update any device"
on public.devices for update
using (auth.jwt() ->> 'role' = 'admin');
```

---

## Routing Constants

```ts
// lib/constants/routes.ts
export const Routes = {
  login: '/login',
  dashboard: '/dashboard',
  devices: '/devices',
  device: (id: string) => `/devices/${id}`,
  users: '/users',
  user: (id: string) => `/users/${id}`,
  brands: '/brands',
  categories: '/categories',
  conditions: '/conditions',
  safeTrading: '/safe-trading',
  safeTradingRequest: (id: string) => `/safe-trading/${id}`,
  ratings: '/ratings',
  settings: '/settings',
} as const
```

Always use `Routes.*` constants — never hardcode route strings in components.

---

## Coding Conventions

- **TypeScript strict mode** — `noImplicitAny`, `strictNullChecks` always on
- **Server vs Client** — default to Server Components; add `'use client'` only when needed (interactivity, browser APIs, TanStack Query)
- **Server Actions over Route Handlers** — prefer Server Actions for mutations; use Route Handlers only for webhooks or non-Next.js callers
- **Named exports** — no default exports except for `page.tsx`, `layout.tsx`, and `error.tsx` (Next.js convention)
- **Component naming** — PascalCase for components, kebab-case for files
- **No inline styles** — Tailwind classes only; use `cn()` utility for conditional classes
- **Error boundaries** — add `error.tsx` in each route segment that fetches data
- **Loading states** — add `loading.tsx` for routes with slow server-side fetches
- **`_components/` are private** — never import from another route's `_components/`

---

## shadcn/ui Usage

Components are added via CLI and live in `src/components/ui/`. Never edit them directly.

```bash
# Add a new shadcn component
npx shadcn@latest add dialog
npx shadcn@latest add data-table
npx shadcn@latest add badge
```

Use the `cn()` utility for all className merging:

```ts
// lib/utils/cn.ts
import { clsx, type ClassValue } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
```

---

## Key Packages

```json
{
  "dependencies": {
    "next": "^15.x.x",
    "react": "^19.x.x",
    "typescript": "^5.x.x",
    "@supabase/supabase-js": "^2.x.x",
    "@supabase/ssr": "^0.x.x",
    "@tanstack/react-query": "^5.x.x",
    "@tanstack/react-table": "^8.x.x",
    "react-hook-form": "^7.x.x",
    "@hookform/resolvers": "^3.x.x",
    "zod": "^3.x.x",
    "zustand": "^5.x.x",
    "recharts": "^2.x.x",
    "lucide-react": "latest",
    "sonner": "^1.x.x",
    "clsx": "^2.x.x",
    "tailwind-merge": "^2.x.x",
    "date-fns": "^3.x.x"
  },
  "devDependencies": {
    "tailwindcss": "^4.x.x",
    "@types/node": "^20.x.x",
    "@types/react": "^19.x.x"
  }
}
```

---

## Scripts

```bash
# Development
npm run dev

# Type check
npm run typecheck       # tsc --noEmit

# Lint
npm run lint            # next lint

# Build
npm run build

# Generate Supabase types (run after schema changes)
npm run gen:types       # npx supabase gen types typescript --project-id ... > src/types/database.types.ts
```

---

## Git Conventions

- Branch naming: `feature/<n>`, `fix/<n>`, `chore/<n>`
- Commit format: `feat: add device approval flow`, `fix: pagination not resetting on filter change`
- Never commit `.env.local`, `.env*.local`
- `src/types/database.types.ts` is generated — commit it, but always regenerate from source, never hand-edit

---

## What This Project Does NOT Handle

| Concern | Handled By |
|---|---|
| Mobile buyer/seller UI | Flutter app |
| AI Agent chat for sellers | Flutter app + dedicated backend |
| Real-time chat messages (buyer–seller) | Flutter app + Supabase Realtime |
| Group chat (safe trading) | Flutter app + Admin dashboard + Supabase Realtime |
| Payment webhook processing | Dedicated backend |
| Push notifications | Dedicated backend |
| Elasticsearch indexing | Dedicated backend |
| Public device browsing | Flutter app |
