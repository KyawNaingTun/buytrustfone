'use client'

import { useMemo, useState, useTransition } from 'react'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import { format, formatDistanceToNow } from 'date-fns'
import { Check, RefreshCw, X } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import {
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
} from '@/components/ui/tabs'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import { Textarea } from '@/components/ui/textarea'
import {
  PAYMENT_METHOD_LABELS,
  TOPUP_STATUSES,
  type PaymentMethod,
  type TopupRequestListItem,
  type TopupStatus,
} from '@/types/credits.types'
import { approveTopup, rejectTopup } from '../actions'
import { TopupStatusBadge } from './topup-status-badge'

const STATUS_TAB_LABELS: Record<TopupStatus, string> = {
  pending: 'Pending',
  approved: 'Approved',
  rejected: 'Rejected',
}

function formatMmk(amount: number): string {
  return `${amount.toLocaleString()} MMK`
}

function formatPaymentMethod(method: string): string {
  return (
    PAYMENT_METHOD_LABELS[method as PaymentMethod] ?? method.toUpperCase()
  )
}

export function TopupTable({
  initialData,
}: {
  initialData: TopupRequestListItem[]
}) {
  const router = useRouter()
  const [tab, setTab] = useState<TopupStatus>('pending')
  const [isRefreshing, startRefresh] = useTransition()

  const grouped = useMemo(() => {
    const out: Record<TopupStatus, TopupRequestListItem[]> = {
      pending: [],
      approved: [],
      rejected: [],
    }
    for (const item of initialData) {
      if (item.status in out) out[item.status].push(item)
    }
    return out
  }, [initialData])

  const handleRefresh = () => startRefresh(() => router.refresh())

  return (
    <div className="space-y-4">
      <Tabs
        value={tab}
        onValueChange={(v) => setTab(v as TopupStatus)}
        className="space-y-4"
      >
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <TabsList>
            {TOPUP_STATUSES.map((s) => {
              const count = grouped[s].length
              return (
                <TabsTrigger key={s} value={s} className="gap-2">
                  <span>{STATUS_TAB_LABELS[s]}</span>
                  <span
                    className={cn(
                      'inline-flex h-5 min-w-5 items-center justify-center rounded-full px-1 text-xs',
                      s === 'pending' && count > 0
                        ? 'bg-amber-500/20 text-amber-700 dark:text-amber-400'
                        : 'bg-muted text-muted-foreground',
                    )}
                  >
                    {count}
                  </span>
                </TabsTrigger>
              )
            })}
          </TabsList>

          <Button
            size="sm"
            variant="outline"
            onClick={handleRefresh}
            disabled={isRefreshing}
            className="gap-1.5"
          >
            <RefreshCw
              className={cn('size-4', isRefreshing && 'animate-spin')}
            />
            {isRefreshing ? 'Refreshing…' : 'Refresh'}
          </Button>
        </div>

        {TOPUP_STATUSES.map((status) => (
          <TabsContent key={status} value={status}>
            <TopupListTable
              rows={grouped[status]}
              showActions={status === 'pending'}
            />
          </TabsContent>
        ))}
      </Tabs>
    </div>
  )
}

function TopupListTable({
  rows,
  showActions,
}: {
  rows: TopupRequestListItem[]
  showActions: boolean
}) {
  const colCount = showActions ? 7 : 6
  return (
    <div className="rounded-md border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>User</TableHead>
            <TableHead>Package</TableHead>
            <TableHead>Amount</TableHead>
            <TableHead>Payment</TableHead>
            <TableHead>Submitted</TableHead>
            <TableHead>Status</TableHead>
            {showActions && (
              <TableHead className="text-right">Actions</TableHead>
            )}
          </TableRow>
        </TableHeader>
        <TableBody>
          {rows.length === 0 ? (
            <TableRow>
              <TableCell
                colSpan={colCount}
                className="h-24 text-center text-muted-foreground"
              >
                No top-up requests in this state.
              </TableCell>
            </TableRow>
          ) : (
            rows.map((row) => (
              <TopupRow key={row.id} row={row} showActions={showActions} />
            ))
          )}
        </TableBody>
      </Table>
    </div>
  )
}

function TopupRow({
  row,
  showActions,
}: {
  row: TopupRequestListItem
  showActions: boolean
}) {
  const submittedRel = row.created_at
    ? formatDistanceToNow(new Date(row.created_at), { addSuffix: true })
    : '—'
  const submittedAbs = row.created_at
    ? format(new Date(row.created_at), 'dd MMM yyyy, HH:mm')
    : ''

  return (
    <TableRow>
      <TableCell>
        <div className="flex flex-col">
          <span className="font-medium">{row.user?.name ?? 'Unknown user'}</span>
          <span className="font-mono text-xs text-muted-foreground">
            {row.user_id.slice(0, 8)}
          </span>
        </div>
      </TableCell>
      <TableCell>
        <div className="flex flex-col">
          <span className="font-medium">{row.package?.name ?? 'Unknown'}</span>
          <span className="text-xs text-muted-foreground">
            {row.credits} credits
          </span>
        </div>
      </TableCell>
      <TableCell className="font-medium">{formatMmk(row.amount_mmk)}</TableCell>
      <TableCell>
        <div className="flex flex-col gap-1">
          <span>{formatPaymentMethod(row.payment_method)}</span>
          {row.screenshot_url && (
            <ScreenshotDialog url={row.screenshot_url} />
          )}
          {row.payment_ref && (
            <span className="font-mono text-xs text-muted-foreground">
              {row.payment_ref}
            </span>
          )}
          {!row.screenshot_url && !row.payment_ref && (
            <span className="text-xs text-muted-foreground italic">
              No proof attached
            </span>
          )}
        </div>
      </TableCell>
      <TableCell>
        <div className="flex flex-col" title={submittedAbs}>
          <span>{submittedRel}</span>
        </div>
      </TableCell>
      <TableCell>
        <div className="flex flex-col gap-1">
          <TopupStatusBadge status={row.status} />
          {row.status === 'rejected' && row.note && (
            <span
              className="max-w-[200px] truncate text-xs text-red-700 dark:text-red-400"
              title={row.note}
            >
              {row.note}
            </span>
          )}
        </div>
      </TableCell>
      {showActions && (
        <TableCell className="text-right">
          <div className="flex justify-end gap-1.5">
            <ApproveButton requestId={row.id} />
            <RejectDialog requestId={row.id} />
          </div>
        </TableCell>
      )}
    </TableRow>
  )
}

function ScreenshotDialog({ url }: { url: string }) {
  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button size="sm" variant="ghost" className="gap-1.5">
          <span className="relative inline-block size-6 overflow-hidden rounded-sm border">
            <Image
              src={url}
              alt="Payment proof"
              fill
              sizes="24px"
              className="object-cover"
              unoptimized
            />
          </span>
          View
        </Button>
      </DialogTrigger>
      <DialogContent className="max-w-3xl">
        <DialogHeader>
          <DialogTitle>Payment proof</DialogTitle>
          <DialogDescription>
            Verify the transaction in your KBZPay / Wave Money app before
            approving.
          </DialogDescription>
        </DialogHeader>
        <div className="relative max-h-[70vh] w-full overflow-auto">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src={url}
            alt="Payment proof"
            className="mx-auto h-auto w-full max-w-full object-contain"
          />
        </div>
      </DialogContent>
    </Dialog>
  )
}

function ApproveButton({ requestId }: { requestId: string }) {
  const [isPending, startTransition] = useTransition()

  const handleApprove = () => {
    startTransition(async () => {
      try {
        await approveTopup(requestId)
        toast.success('Top-up approved.')
      } catch (err) {
        toast.error(
          err instanceof Error ? err.message : 'Failed to approve top-up.',
        )
      }
    })
  }

  return (
    <Button
      size="sm"
      onClick={handleApprove}
      disabled={isPending}
      className="gap-1.5"
    >
      <Check className="size-4" />
      {isPending ? 'Approving…' : 'Approve'}
    </Button>
  )
}

function RejectDialog({ requestId }: { requestId: string }) {
  const [open, setOpen] = useState(false)
  const [note, setNote] = useState('')
  const [isPending, startTransition] = useTransition()

  const handleReject = () => {
    if (note.trim().length === 0) {
      toast.error('Please provide a reason for rejection.')
      return
    }
    startTransition(async () => {
      try {
        await rejectTopup(requestId, note)
        toast.success('Top-up rejected.')
        setOpen(false)
        setNote('')
      } catch (err) {
        toast.error(
          err instanceof Error ? err.message : 'Failed to reject top-up.',
        )
      }
    })
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button size="sm" variant="destructive" className="gap-1.5">
          <X className="size-4" />
          Reject
        </Button>
      </DialogTrigger>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Reject top-up request</DialogTitle>
          <DialogDescription>
            The user will see this reason. Be specific (e.g. &quot;Payment not
            found in KBZPay&quot;).
          </DialogDescription>
        </DialogHeader>
        <Textarea
          value={note}
          onChange={(e) => setNote(e.target.value)}
          placeholder="Reason for rejection…"
          rows={4}
          maxLength={500}
        />
        <DialogFooter>
          <Button
            variant="outline"
            onClick={() => setOpen(false)}
            disabled={isPending}
          >
            Cancel
          </Button>
          <Button
            variant="destructive"
            onClick={handleReject}
            disabled={isPending}
          >
            {isPending ? 'Rejecting…' : 'Reject'}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
