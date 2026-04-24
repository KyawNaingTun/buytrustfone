import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import type { SafeTradingListItem } from '@/types/safe-trading.types'
import { SafeTradingTable } from './_components/safe-trading-table'

const LIST_SELECT = `
  id,
  status,
  created_at,
  payment_verified_at,
  delivery_verified_at,
  completed_at,
  buyer_id,
  seller_id,
  admin_id,
  conversation_id,
  buyer:users!safe_trading_requests_buyer_id_fkey(id, name, avatar_url),
  seller:users!safe_trading_requests_seller_id_fkey(id, name, avatar_url),
  admin:users!safe_trading_requests_admin_id_fkey(id, name, avatar_url)
`

export default async function SafeTradingPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.safeTradingRequests)
    .select(LIST_SELECT)
    .order('created_at', { ascending: false })
    .returns<SafeTradingListItem[]>()

  if (error) {
    throw new Error(`Failed to load safe trading requests: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">
          Safe Trading
        </h1>
        <p className="text-sm text-muted-foreground">
          Mediate buyer–seller trades. Accept a request to join the group
          chat and verify payment, delivery, and completion.
        </p>
      </div>

      <SafeTradingTable initialData={data ?? []} />
    </div>
  )
}
