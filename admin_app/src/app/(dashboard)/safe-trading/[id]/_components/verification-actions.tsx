'use client'

import { useState, useTransition } from 'react'
import {
  AlertTriangle,
  Check,
  CheckCircle2,
  CreditCard,
  PackageCheck,
  UserCheck,
  X,
} from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '@/components/ui/alert-dialog'
import type { SafeTradingStatus } from '@/types/safe-trading.types'
import {
  acceptSafeTradingRequest,
  completeSafeTrading,
  markDisputed,
  rejectSafeTradingRequest,
  verifyDelivery,
  verifyPayment,
} from '../actions'

type ActionKey =
  | 'accept'
  | 'reject'
  | 'verifyPayment'
  | 'verifyDelivery'
  | 'complete'
  | 'dispute'

type Config = {
  label: string
  successMsg: string
  icon: typeof Check
  variant?: 'default' | 'outline' | 'destructive'
  confirmTitle: string
  confirmBody: string
  run: (id: string) => Promise<void>
  availableIn: SafeTradingStatus[]
}

const ACTIONS: Record<ActionKey, Config> = {
  accept: {
    label: 'Accept & join chat',
    successMsg: 'Request accepted. You have joined the group chat.',
    icon: UserCheck,
    confirmTitle: 'Accept this safe trading request?',
    confirmBody:
      'You will be added to the buyer–seller conversation as an admin participant. The conversation will be upgraded to a group chat.',
    run: acceptSafeTradingRequest,
    availableIn: ['pending'],
  },
  reject: {
    label: 'Reject',
    successMsg: 'Request rejected.',
    icon: X,
    variant: 'outline',
    confirmTitle: 'Reject this safe trading request?',
    confirmBody:
      'The buyer and seller will see the request as rejected. This cannot be undone.',
    run: rejectSafeTradingRequest,
    availableIn: ['pending'],
  },
  verifyPayment: {
    label: 'Verify payment',
    successMsg: 'Payment marked as verified.',
    icon: CreditCard,
    confirmTitle: 'Mark payment as verified?',
    confirmBody:
      'Confirm that the buyer has paid and you have verified the evidence.',
    run: verifyPayment,
    availableIn: ['accepted'],
  },
  verifyDelivery: {
    label: 'Verify delivery',
    successMsg: 'Delivery marked as verified.',
    icon: PackageCheck,
    confirmTitle: 'Mark delivery as verified?',
    confirmBody:
      'Confirm that the device has reached the buyer and delivery evidence has been reviewed.',
    run: verifyDelivery,
    availableIn: ['payment_verified'],
  },
  complete: {
    label: 'Mark completed',
    successMsg: 'Trade completed.',
    icon: CheckCircle2,
    confirmTitle: 'Complete this trade?',
    confirmBody:
      'This closes the safe trading flow as successful. The participants will be notified.',
    run: completeSafeTrading,
    availableIn: ['delivery_verified'],
  },
  dispute: {
    label: 'Mark disputed',
    successMsg: 'Request marked as disputed.',
    icon: AlertTriangle,
    variant: 'destructive',
    confirmTitle: 'Mark this request as disputed?',
    confirmBody:
      'Use this when the trade cannot proceed normally and needs further investigation.',
    run: markDisputed,
    availableIn: ['pending', 'accepted', 'payment_verified', 'delivery_verified'],
  },
}

export function VerificationActions({
  requestId,
  status,
}: {
  requestId: string
  status: SafeTradingStatus
}) {
  const [isPending, startTransition] = useTransition()
  const [confirming, setConfirming] = useState<ActionKey | null>(null)

  const visibleActions = (Object.keys(ACTIONS) as ActionKey[]).filter((k) =>
    ACTIONS[k].availableIn.includes(status),
  )

  if (visibleActions.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">
        No admin actions are available for a <strong>{status}</strong>{' '}
        request.
      </p>
    )
  }

  const confirmConfig = confirming ? ACTIONS[confirming] : null

  const runConfirmed = () => {
    if (!confirming) return
    const cfg = ACTIONS[confirming]
    const key = confirming
    setConfirming(null)
    startTransition(async () => {
      try {
        await cfg.run(requestId)
        toast.success(ACTIONS[key].successMsg)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Action failed.')
      }
    })
  }

  return (
    <>
      <div className="flex flex-wrap gap-2">
        {visibleActions.map((key) => {
          const cfg = ACTIONS[key]
          const Icon = cfg.icon
          return (
            <Button
              key={key}
              variant={cfg.variant ?? 'default'}
              onClick={() => setConfirming(key)}
              disabled={isPending}
              className="gap-1.5"
            >
              <Icon className="size-4" />
              {cfg.label}
            </Button>
          )
        })}
      </div>

      <AlertDialog
        open={confirming !== null}
        onOpenChange={(open) => {
          if (!open) setConfirming(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              {confirmConfig?.confirmTitle ?? ''}
            </AlertDialogTitle>
            <AlertDialogDescription>
              {confirmConfig?.confirmBody ?? ''}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={isPending}
              className={
                confirmConfig?.variant === 'destructive'
                  ? 'bg-destructive text-white hover:bg-destructive/90'
                  : undefined
              }
              onClick={(e) => {
                e.preventDefault()
                runConfirmed()
              }}
            >
              {isPending ? 'Working…' : 'Confirm'}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  )
}
