import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'
import type { TopupStatus } from '@/types/credits.types'

const STATUS_STYLES: Record<TopupStatus, string> = {
  pending:
    'border-amber-500/30 bg-amber-500/15 text-amber-700 dark:text-amber-400',
  approved:
    'border-green-500/30 bg-green-500/15 text-green-700 dark:text-green-400',
  rejected:
    'border-red-500/30 bg-red-500/15 text-red-700 dark:text-red-400',
}

const STATUS_LABELS: Record<TopupStatus, string> = {
  pending: 'Pending',
  approved: 'Approved',
  rejected: 'Rejected',
}

export function TopupStatusBadge({ status }: { status: TopupStatus }) {
  return (
    <Badge variant="outline" className={cn(STATUS_STYLES[status])}>
      {STATUS_LABELS[status]}
    </Badge>
  )
}

export { STATUS_LABELS as TOPUP_STATUS_LABELS }
