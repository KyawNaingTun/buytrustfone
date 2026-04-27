import Link from 'next/link'
import { notFound } from 'next/navigation'
import { format } from 'date-fns'
import {
  ArrowLeft,
  Check,
  CheckCircle2,
  Circle,
  CreditCard,
  PackageCheck,
  UserCheck,
  type LucideIcon,
} from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { cn } from '@/lib/utils'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import type {
  MessageRow,
  ParticipantRole,
  SafeTradingDetail,
  SafeTradingStatus,
  UserRef,
} from '@/types/safe-trading.types'
import { SafeTradingStatusBadge } from '../_components/safe-trading-status-badge'
import { VerificationActions } from './_components/verification-actions'
import { GroupChatPanel } from './_components/group-chat-panel'

const DETAIL_SELECT = `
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
  admin:users!safe_trading_requests_admin_id_fkey(id, name, avatar_url),
  conversation:conversations!safe_trading_requests_conversation_id_fkey(id, is_group_chat, device_id)
`

type TimelineStep = {
  key: 'pending' | 'accepted' | 'payment_verified' | 'delivery_verified' | 'completed'
  label: string
  description: string
  icon: LucideIcon
  timestamp: string | null
}

export default async function SafeTradingDetailPage({
  params,
}: {
  params: Promise<{ id: string }>
}) {
  const { id } = await params
  const supabase = await createSupabaseServerClient()

  const { data: request, error } = await supabase
    .from(Tables.safeTradingRequests)
    .select(DETAIL_SELECT)
    .eq('id', id)
    .maybeSingle<SafeTradingDetail>()

  if (error) {
    throw new Error(`Failed to load safe trading request: ${error.message}`)
  }
  if (!request) notFound()

  const {
    data: { user: currentUser },
  } = await supabase.auth.getUser()

  const conversationId = request.conversation_id
  const participants = buildParticipants(request)

  let initialMessages: MessageRow[] = []
  if (conversationId) {
    const { data: msgs, error: msgErr } = await supabase
      .from(Tables.messages)
      .select(
        'id, conversation_id, sender_id, content, image_url, created_at, is_flagged',
      )
      .eq('conversation_id', conversationId)
      .order('created_at', { ascending: true })
      .returns<MessageRow[]>()

    if (msgErr) {
      throw new Error(`Failed to load messages: ${msgErr.message}`)
    }
    initialMessages = msgs ?? []
  }

  const timeline = buildTimeline(request)
  const status = request.status

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
        <div className="space-y-2">
          <Button asChild variant="ghost" size="sm" className="-ml-3 gap-1">
            <Link href={Routes.safeTrading}>
              <ArrowLeft className="size-4" />
              Back to safe trading
            </Link>
          </Button>
          <div className="flex flex-wrap items-center gap-3">
            <h1 className="text-2xl font-semibold tracking-tight">
              Request{' '}
              <span className="font-mono text-xl">
                {request.id.slice(0, 8)}
              </span>
            </h1>
            <SafeTradingStatusBadge status={status} />
          </div>
          <p className="text-sm text-muted-foreground">
            Opened{' '}
            {request.created_at
              ? format(new Date(request.created_at), 'dd MMM yyyy, HH:mm')
              : '—'}
          </p>
        </div>
      </div>

      <div className="grid gap-6 lg:grid-cols-3">
        <div className="space-y-6 lg:col-span-2">
          <Card>
            <CardHeader>
              <CardTitle>Admin actions</CardTitle>
            </CardHeader>
            <CardContent>
              <VerificationActions requestId={request.id} status={status} />
            </CardContent>
          </Card>

          {conversationId ? (
            <GroupChatPanel
              conversationId={conversationId}
              currentAdminId={currentUser?.id ?? null}
              participants={participants}
              initialMessages={initialMessages}
            />
          ) : (
            <Card>
              <CardHeader>
                <CardTitle>Group chat</CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm text-muted-foreground">
                  This request has no linked conversation.
                </p>
              </CardContent>
            </Card>
          )}
        </div>

        <div className="space-y-6">
          <Card>
            <CardHeader>
              <CardTitle>Timeline</CardTitle>
            </CardHeader>
            <CardContent>
              <Timeline steps={timeline} currentStatus={status} />
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Participants</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <ParticipantRow label="Buyer" user={request.buyer} />
              <Separator />
              <ParticipantRow label="Seller" user={request.seller} />
              <Separator />
              <ParticipantRow
                label="Admin"
                user={request.admin}
                placeholder="Not yet assigned"
              />
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}

function buildParticipants(
  request: SafeTradingDetail,
): { user: UserRef; role: ParticipantRole }[] {
  const out: { user: UserRef; role: ParticipantRole }[] = []
  if (request.buyer) out.push({ user: request.buyer, role: 'buyer' })
  if (request.seller) out.push({ user: request.seller, role: 'seller' })
  if (request.admin) out.push({ user: request.admin, role: 'admin' })
  return out
}

function buildTimeline(request: SafeTradingDetail): TimelineStep[] {
  return [
    {
      key: 'pending',
      label: 'Request opened',
      description: 'Buyer initiated the safe trading request.',
      icon: Circle,
      timestamp: request.created_at,
    },
    {
      key: 'accepted',
      label: 'Accepted by admin',
      description: 'Admin joined the conversation to mediate.',
      icon: UserCheck,
      timestamp: request.admin_id ? request.created_at : null,
    },
    {
      key: 'payment_verified',
      label: 'Payment verified',
      description: 'Buyer payment was confirmed by the admin.',
      icon: CreditCard,
      timestamp: request.payment_verified_at,
    },
    {
      key: 'delivery_verified',
      label: 'Delivery verified',
      description: 'Device delivery was confirmed by the admin.',
      icon: PackageCheck,
      timestamp: request.delivery_verified_at,
    },
    {
      key: 'completed',
      label: 'Trade completed',
      description: 'Trade closed successfully.',
      icon: CheckCircle2,
      timestamp: request.completed_at,
    },
  ]
}

function Timeline({
  steps,
  currentStatus,
}: {
  steps: TimelineStep[]
  currentStatus: SafeTradingStatus
}) {
  const reachedIndex = stepsReachedIndex(currentStatus)

  return (
    <ol className="relative space-y-6">
      {steps.map((step, idx) => {
        const reached = idx <= reachedIndex
        const Icon = step.icon
        const isLast = idx === steps.length - 1
        return (
          <li key={step.key} className="relative flex gap-3 pl-0">
            {!isLast ? (
              <span
                className={cn(
                  'absolute left-[14px] top-8 h-[calc(100%-8px)] w-px',
                  reached ? 'bg-primary' : 'bg-border',
                )}
                aria-hidden
              />
            ) : null}
            <span
              className={cn(
                'flex size-7 shrink-0 items-center justify-center rounded-full border',
                reached
                  ? 'border-primary bg-primary text-primary-foreground'
                  : 'border-border bg-background text-muted-foreground',
              )}
            >
              {reached ? (
                <Check className="size-4" />
              ) : (
                <Icon className="size-4" />
              )}
            </span>
            <div className="flex-1 space-y-1">
              <p
                className={cn(
                  'text-sm font-medium',
                  !reached && 'text-muted-foreground',
                )}
              >
                {step.label}
              </p>
              <p className="text-xs text-muted-foreground">
                {step.description}
              </p>
              {step.timestamp && reached ? (
                <p className="text-xs text-muted-foreground">
                  {format(new Date(step.timestamp), 'dd MMM yyyy, HH:mm')}
                </p>
              ) : null}
            </div>
          </li>
        )
      })}
    </ol>
  )
}

function stepsReachedIndex(status: SafeTradingStatus): number {
  switch (status) {
    case 'pending':
      return 0
    case 'accepted':
      return 1
    case 'payment_verified':
      return 2
    case 'delivery_verified':
      return 3
    case 'completed':
      return 4
    case 'rejected':
      return 0
    case 'disputed':
      return 1
  }
}

function ParticipantRow({
  label,
  user,
  placeholder = '—',
}: {
  label: string
  user: UserRef | null
  placeholder?: string
}) {
  return (
    <div className="space-y-1">
      <p className="text-xs font-medium uppercase text-muted-foreground">
        {label}
      </p>
      {user ? (
        <div>
          <p className="text-sm font-medium">{user.name ?? 'Unnamed user'}</p>
          <p className="text-xs text-muted-foreground">{user.id}</p>
        </div>
      ) : (
        <p className="text-sm text-muted-foreground">{placeholder}</p>
      )}
    </div>
  )
}
