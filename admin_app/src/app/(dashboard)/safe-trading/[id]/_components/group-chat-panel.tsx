'use client'

import {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  useTransition,
} from 'react'
import { format } from 'date-fns'
import { Send, ShieldCheck } from 'lucide-react'
import { toast } from 'sonner'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Textarea } from '@/components/ui/textarea'
import { cn } from '@/lib/utils'
import { createSupabaseBrowserClient } from '@/lib/supabase/client'
import type {
  MessageRow,
  ParticipantRole,
  UserRef,
} from '@/types/safe-trading.types'
import { sendGroupChatMessage } from '../actions'

const ROLE_LABEL: Record<ParticipantRole, string> = {
  buyer: 'BUYER',
  seller: 'SELLER',
  admin: 'ADMIN',
}

const ROLE_STYLES: Record<ParticipantRole, string> = {
  buyer:
    'border-blue-500/30 bg-blue-500/15 text-blue-700 dark:text-blue-400',
  seller:
    'border-emerald-500/30 bg-emerald-500/15 text-emerald-700 dark:text-emerald-400',
  admin:
    'border-violet-500/30 bg-violet-500/15 text-violet-700 dark:text-violet-400',
}

type ParticipantInfo = {
  user: UserRef
  role: ParticipantRole
}

type Props = {
  conversationId: string
  currentAdminId: string | null
  participants: ParticipantInfo[]
  initialMessages: MessageRow[]
}

export function GroupChatPanel({
  conversationId,
  currentAdminId,
  participants,
  initialMessages,
}: Props) {
  const [messages, setMessages] = useState<MessageRow[]>(initialMessages)
  const [draft, setDraft] = useState('')
  const [isSending, startSending] = useTransition()
  const scrollRef = useRef<HTMLDivElement | null>(null)

  const participantMap = useMemo(() => {
    const map = new Map<string, ParticipantInfo>()
    for (const p of participants) {
      map.set(p.user.id, p)
    }
    return map
  }, [participants])

  useEffect(() => {
    const supabase = createSupabaseBrowserClient()
    const channel = supabase
      .channel(`group-chat:${conversationId}`)
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'messages',
          filter: `conversation_id=eq.${conversationId}`,
        },
        (payload) => {
          const next = payload.new as MessageRow
          setMessages((prev) => {
            if (prev.some((m) => m.id === next.id)) return prev
            return [...prev, next]
          })
        },
      )
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [conversationId])

  useEffect(() => {
    scrollRef.current?.scrollTo({
      top: scrollRef.current.scrollHeight,
      behavior: 'smooth',
    })
  }, [messages])

  const handleSend = useCallback(() => {
    const content = draft.trim()
    if (!content) return

    startSending(async () => {
      try {
        const inserted = await sendGroupChatMessage({ conversationId, content })
        setMessages((prev) => {
          if (prev.some((m) => m.id === inserted.id)) return prev
          return [...prev, inserted]
        })
        setDraft('')
      } catch (err) {
        toast.error(
          err instanceof Error ? err.message : 'Failed to send message.',
        )
      }
    })
  }, [conversationId, draft])

  return (
    <div className="flex h-[600px] flex-col overflow-hidden rounded-md border bg-card">
      <div className="flex items-center justify-between gap-2 border-b px-4 py-3">
        <div className="flex items-center gap-2">
          <ShieldCheck className="size-4 text-primary" />
          <h2 className="text-sm font-semibold">Group chat</h2>
          <span className="text-xs text-muted-foreground">
            {participants.length} participants
          </span>
        </div>
        <div className="flex -space-x-2">
          {participants.map((p) => (
            <Avatar
              key={p.user.id}
              className="size-7 border-2 border-background"
              title={`${p.user.name ?? 'Unknown'} · ${ROLE_LABEL[p.role]}`}
            >
              {p.user.avatar_url ? (
                <AvatarImage src={p.user.avatar_url} alt="" />
              ) : null}
              <AvatarFallback className="text-[10px]">
                {initialsFor(p.user.name)}
              </AvatarFallback>
            </Avatar>
          ))}
        </div>
      </div>

      <div
        ref={scrollRef}
        className="flex-1 space-y-3 overflow-y-auto px-4 py-4"
      >
        {messages.length === 0 ? (
          <p className="py-8 text-center text-sm text-muted-foreground">
            No messages yet. Start the conversation below.
          </p>
        ) : (
          messages.map((msg) => {
            const sender = msg.sender_id
              ? participantMap.get(msg.sender_id)
              : undefined
            const isSelf =
              currentAdminId !== null && msg.sender_id === currentAdminId
            return (
              <MessageBubble
                key={msg.id}
                message={msg}
                sender={sender}
                isSelf={isSelf}
              />
            )
          })
        )}
      </div>

      <div className="border-t px-4 py-3">
        <div className="flex items-end gap-2">
          <Textarea
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault()
                handleSend()
              }
            }}
            placeholder="Message the buyer and seller as an admin…"
            rows={2}
            className="min-h-[60px] flex-1 resize-none"
            disabled={isSending}
          />
          <Button
            onClick={handleSend}
            disabled={isSending || draft.trim().length === 0}
            className="gap-1.5"
          >
            <Send className="size-4" />
            {isSending ? 'Sending…' : 'Send'}
          </Button>
        </div>
      </div>
    </div>
  )
}

function MessageBubble({
  message,
  sender,
  isSelf,
}: {
  message: MessageRow
  sender: ParticipantInfo | undefined
  isSelf: boolean
}) {
  const role = sender?.role
  const name = sender?.user.name ?? 'Unknown'
  const avatar = sender?.user.avatar_url

  return (
    <div
      className={cn(
        'flex gap-2',
        isSelf ? 'flex-row-reverse text-right' : 'flex-row text-left',
      )}
    >
      <Avatar className="size-8 shrink-0">
        {avatar ? <AvatarImage src={avatar} alt="" /> : null}
        <AvatarFallback className="text-[10px]">
          {initialsFor(name)}
        </AvatarFallback>
      </Avatar>
      <div className={cn('flex max-w-[70%] flex-col gap-1', isSelf && 'items-end')}>
        <div
          className={cn(
            'flex items-center gap-2',
            isSelf && 'flex-row-reverse',
          )}
        >
          <span className="text-xs font-medium">{name}</span>
          {role ? (
            <Badge
              variant="outline"
              className={cn('text-[10px]', ROLE_STYLES[role])}
            >
              {ROLE_LABEL[role]}
            </Badge>
          ) : null}
          {message.created_at ? (
            <span className="text-[10px] text-muted-foreground">
              {format(new Date(message.created_at), 'HH:mm')}
            </span>
          ) : null}
        </div>
        <div
          className={cn(
            'whitespace-pre-wrap rounded-md px-3 py-2 text-sm',
            isSelf
              ? 'bg-primary text-primary-foreground'
              : 'bg-muted text-foreground',
          )}
        >
          {message.content}
        </div>
      </div>
    </div>
  )
}

function initialsFor(name: string | null | undefined): string {
  if (!name) return '?'
  const parts = name.trim().split(/\s+/)
  const first = parts[0]?.[0] ?? ''
  const second = parts[1]?.[0] ?? ''
  return (first + second).toUpperCase() || '?'
}
