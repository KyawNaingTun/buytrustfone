import Link from 'next/link'
import { startOfMonth } from 'date-fns'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import type { TopupRequestListItem } from '@/types/credits.types'
import { TopupTable } from './_components/topup-table'

const LIST_SELECT = `
  id,
  user_id,
  package_id,
  credits,
  amount_mmk,
  payment_method,
  payment_ref,
  screenshot_url,
  status,
  approved_by,
  approved_at,
  rejected_at,
  note,
  created_at,
  user:users!topup_requests_user_id_fkey(id, name, avatar_url),
  package:credit_packages(id, name, credits, bonus, price_mmk)
`

export default async function CreditsPage() {
  const supabase = await createSupabaseServerClient()
  const monthStart = startOfMonth(new Date()).toISOString()

  const [requestsRes, monthlyApprovedRes, monthlySpendRes] = await Promise.all([
    supabase
      .from(Tables.topupRequests)
      .select(LIST_SELECT)
      .order('created_at', { ascending: false })
      .returns<TopupRequestListItem[]>(),
    supabase
      .from(Tables.topupRequests)
      .select('credits, amount_mmk')
      .eq('status', 'approved')
      .gte('approved_at', monthStart)
      .returns<{ credits: number; amount_mmk: number }[]>(),
    supabase
      .from(Tables.creditTransactions)
      .select('amount')
      .eq('type', 'spend')
      .gte('created_at', monthStart)
      .returns<{ amount: number }[]>(),
  ])

  if (requestsRes.error) {
    throw new Error(`Failed to load top-up requests: ${requestsRes.error.message}`)
  }

  const requests = requestsRes.data ?? []
  const pendingCount = requests.filter((r) => r.status === 'pending').length
  const monthlyApproved = monthlyApprovedRes.data ?? []
  const creditsSold = monthlyApproved.reduce((s, r) => s + r.credits, 0)
  const revenueMmk = monthlyApproved.reduce((s, r) => s + r.amount_mmk, 0)
  const creditsSpent = (monthlySpendRes.data ?? []).reduce(
    (s, r) => s + Math.abs(r.amount),
    0,
  )

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight">Credits</h1>
          <p className="text-sm text-muted-foreground">
            Approve top-up requests after verifying payment in KBZPay / Wave
            Money.
          </p>
        </div>
        <div className="flex gap-2">
          <Button asChild variant="outline">
            <Link href={Routes.creditRates}>Spend rates</Link>
          </Button>
          <Button asChild variant="outline">
            <Link href={Routes.creditEarningRules}>Earning rules</Link>
          </Button>
          <Button asChild variant="outline">
            <Link href={Routes.creditPackages}>Manage packages</Link>
          </Button>
        </div>
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <MetricCard
          label="Pending requests"
          value={pendingCount.toLocaleString()}
          highlight={pendingCount > 0}
        />
        <MetricCard
          label="Credits sold this month"
          value={creditsSold.toLocaleString()}
        />
        <MetricCard
          label="Credits spent this month"
          value={creditsSpent.toLocaleString()}
        />
        <MetricCard
          label="Top-up revenue this month"
          value={`${revenueMmk.toLocaleString()} MMK`}
        />
      </div>

      <TopupTable initialData={requests} />
    </div>
  )
}

function MetricCard({
  label,
  value,
  highlight,
}: {
  label: string
  value: string
  highlight?: boolean
}) {
  return (
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-sm font-medium text-muted-foreground">
          {label}
        </CardTitle>
      </CardHeader>
      <CardContent>
        <div
          className={
            highlight
              ? 'text-3xl font-semibold text-amber-600 dark:text-amber-400'
              : 'text-3xl font-semibold'
          }
        >
          {value}
        </div>
      </CardContent>
    </Card>
  )
}
