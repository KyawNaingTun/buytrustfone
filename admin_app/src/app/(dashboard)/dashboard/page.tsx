import { subDays } from 'date-fns'
import { Clock, ShieldCheck, Smartphone, UserPlus } from 'lucide-react'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import {
  DevicesByStatusChart,
  type DeviceStatusDatum,
} from './_components/devices-by-status-chart'

const DEVICE_STATUSES: DeviceStatusDatum['status'][] = [
  'pending',
  'active',
  'sold',
  'rejected',
]

const STATUS_LABELS: Record<DeviceStatusDatum['status'], string> = {
  pending: 'Pending',
  active: 'Active',
  sold: 'Sold',
  rejected: 'Rejected',
}

const ACTIVE_SAFE_TRADING_STATUSES = [
  'pending',
  'accepted',
  'payment_verified',
  'delivery_verified',
]

export default async function DashboardPage() {
  const supabase = await createSupabaseServerClient()
  const sevenDaysAgo = subDays(new Date(), 7).toISOString()

  const [
    pendingRes,
    activeRes,
    soldRes,
    rejectedRes,
    newUsersRes,
    activeSafeTradingRes,
  ] = await Promise.all([
    supabase
      .from(Tables.devices)
      .select('*', { count: 'exact', head: true })
      .eq('status', 'pending'),
    supabase
      .from(Tables.devices)
      .select('*', { count: 'exact', head: true })
      .eq('status', 'active'),
    supabase
      .from(Tables.devices)
      .select('*', { count: 'exact', head: true })
      .eq('status', 'sold'),
    supabase
      .from(Tables.devices)
      .select('*', { count: 'exact', head: true })
      .eq('status', 'rejected'),
    supabase
      .from(Tables.users)
      .select('*', { count: 'exact', head: true })
      .gte('created_at', sevenDaysAgo),
    supabase
      .from(Tables.safeTradingRequests)
      .select('*', { count: 'exact', head: true })
      .in('status', ACTIVE_SAFE_TRADING_STATUSES),
  ])

  const counts: Record<DeviceStatusDatum['status'], number> = {
    pending: pendingRes.count ?? 0,
    active: activeRes.count ?? 0,
    sold: soldRes.count ?? 0,
    rejected: rejectedRes.count ?? 0,
  }

  const totalDevices =
    counts.pending + counts.active + counts.sold + counts.rejected
  const newUsers = newUsersRes.count ?? 0
  const activeSafeTrading = activeSafeTradingRes.count ?? 0

  const chartData: DeviceStatusDatum[] = DEVICE_STATUSES.map((status) => ({
    status,
    label: STATUS_LABELS[status],
    count: counts[status],
  }))

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Dashboard</h1>
        <p className="text-sm text-muted-foreground">
          Overview of marketplace activity.
        </p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <MetricCard
          title="Total devices"
          value={totalDevices}
          description="All statuses"
          icon={<Smartphone className="size-4" />}
        />
        <MetricCard
          title="Pending approval"
          value={counts.pending}
          description="Awaiting admin review"
          icon={<Clock className="size-4" />}
        />
        <MetricCard
          title="New users (7d)"
          value={newUsers}
          description="Signed up in the last 7 days"
          icon={<UserPlus className="size-4" />}
        />
        <MetricCard
          title="Active safe trading"
          value={activeSafeTrading}
          description="In-flight requests"
          icon={<ShieldCheck className="size-4" />}
        />
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Devices by status</CardTitle>
          <CardDescription>
            Current listing distribution across all statuses.
          </CardDescription>
        </CardHeader>
        <CardContent>
          <DevicesByStatusChart data={chartData} />
        </CardContent>
      </Card>
    </div>
  )
}

function MetricCard({
  title,
  value,
  description,
  icon,
}: {
  title: string
  value: number
  description: string
  icon: React.ReactNode
}) {
  return (
    <Card>
      <CardHeader className="flex-row items-center justify-between space-y-0 pb-2">
        <CardTitle className="text-sm font-medium text-muted-foreground">
          {title}
        </CardTitle>
        <span className="text-muted-foreground">{icon}</span>
      </CardHeader>
      <CardContent>
        <div className="text-3xl font-semibold">{value.toLocaleString()}</div>
        <p className="text-xs text-muted-foreground">{description}</p>
      </CardContent>
    </Card>
  )
}
