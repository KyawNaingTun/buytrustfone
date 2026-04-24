import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'
import type { DeviceStatus } from '@/types/device.types'

const STATUS_STYLES: Record<DeviceStatus, string> = {
  pending:
    'border-amber-500/30 bg-amber-500/15 text-amber-700 dark:text-amber-400',
  active:
    'border-green-500/30 bg-green-500/15 text-green-700 dark:text-green-400',
  sold: 'border-blue-500/30 bg-blue-500/15 text-blue-700 dark:text-blue-400',
  rejected:
    'border-red-500/30 bg-red-500/15 text-red-700 dark:text-red-400',
}

const STATUS_LABELS: Record<DeviceStatus, string> = {
  pending: 'Pending',
  active: 'Active',
  sold: 'Sold',
  rejected: 'Rejected',
}

export function DeviceStatusBadge({ status }: { status: DeviceStatus }) {
  return (
    <Badge
      variant="outline"
      className={cn('capitalize', STATUS_STYLES[status])}
    >
      {STATUS_LABELS[status]}
    </Badge>
  )
}
