import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'
import type { SafeTradingStatus } from '@/types/safe-trading.types'

const STATUS_STYLES: Record<SafeTradingStatus, string> = {
  pending:
    'border-amber-500/30 bg-amber-500/15 text-amber-700 dark:text-amber-400',
  accepted:
    'border-indigo-500/30 bg-indigo-500/15 text-indigo-700 dark:text-indigo-400',
  payment_verified:
    'border-teal-500/30 bg-teal-500/15 text-teal-700 dark:text-teal-400',
  delivery_verified:
    'border-violet-500/30 bg-violet-500/15 text-violet-700 dark:text-violet-400',
  completed:
    'border-green-500/30 bg-green-500/15 text-green-700 dark:text-green-400',
  rejected:
    'border-red-500/30 bg-red-500/15 text-red-700 dark:text-red-400',
  disputed:
    'border-orange-500/30 bg-orange-500/15 text-orange-700 dark:text-orange-400',
}

const STATUS_LABELS: Record<SafeTradingStatus, string> = {
  pending: 'Pending',
  accepted: 'Accepted',
  payment_verified: 'Payment verified',
  delivery_verified: 'Delivery verified',
  completed: 'Completed',
  rejected: 'Rejected',
  disputed: 'Disputed',
}

export function SafeTradingStatusBadge({
  status,
}: {
  status: SafeTradingStatus
}) {
  return (
    <Badge variant="outline" className={cn(STATUS_STYLES[status])}>
      {STATUS_LABELS[status]}
    </Badge>
  )
}

export { STATUS_LABELS as SAFE_TRADING_STATUS_LABELS }
