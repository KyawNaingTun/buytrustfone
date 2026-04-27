'use client'

import {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  useTransition,
} from 'react'
import Image from 'next/image'
import { format } from 'date-fns'
import { ImagePlus, Send, ShieldCheck, X } from 'lucide-react'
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
import { sendGroupChatImage, sendGroupChatMessage } from '../actions'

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

const MAX_IMAGE_BYTES = 5 * 1024 * 1024
const ACCEPTED_IMAGE_TYPES = 'image/jpeg,image/png,image/webp,image/gif'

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
  const [pendingImage, setPendingImage] = useState<File | null>(null)
  const pendingImagePreview = useMemo(
    () => (pendingImage ? URL.createObjectURL(pendingImage) : null),
    [pendingImage],
  )
  const [isSending, startSending] = useTransition()
  const scrollRef = useRef<HTMLDivElement | null>(null)
  const fileInputRef = useRef<HTMLInputElement | null>(null)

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

  useEffect(() => {
    if (!pendingImagePreview) return
    return () => URL.revokeObjectURL(pendingImagePreview)
  }, [pendingImagePreview])

  const clearPendingImage = useCallback(() => {
    setPendingImage(null)
    if (fileInputRef.current) fileInputRef.current.value = ''
  }, [])

  const handleSend = useCallback(() => {
    const content = draft.trim()
    const image = pendingImage
    if (!content && !image) return

    startSending(async () => {
      try {
        const inserted = image
          ? await (() => {
              const fd = new FormData()
              fd.append('conversationId', conversationId)
              fd.append('image', image)
              if (content) fd.append('caption', content)
              return sendGroupChatImage(fd)
            })()
          : await sendGroupChatMessage({ conversationId, content })

        setMessages((prev) => {
          if (prev.some((m) => m.id === inserted.id)) return prev
          return [...prev, inserted]
        })
        setDraft('')
        clearPendingImage()
      } catch (err) {
        toast.error(
          err instanceof Error ? err.message : 'Failed to send message.',
        )
      }
    })
  }, [conversationId, draft, pendingImage, clearPendingImage])

  const handlePickImage = useCallback(
    (e: React.ChangeEvent<HTMLInputElement>) => {
      const file = e.target.files?.[0]
      if (!file) return
      if (file.size > MAX_IMAGE_BYTES) {
        toast.error('Image must be 5 MB or smaller.')
        e.target.value = ''
        return
      }
      setPendingImage(file)
    },
    [],
  )

  const canSend = !isSending && (draft.trim().length > 0 || pendingImage !== null)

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

      <div className="space-y-2 border-t px-4 py-3">
        {pendingImagePreview ? (
          <div className="relative inline-block">
            <Image
              src={pendingImagePreview}
              alt="Selected image preview"
              width={120}
              height={120}
              unoptimized
              className="h-24 w-24 rounded-md border object-cover"
            />
            <button
              type="button"
              onClick={clearPendingImage}
              disabled={isSending}
              className="absolute -right-2 -top-2 flex size-6 items-center justify-center rounded-full border bg-background text-muted-foreground shadow-sm hover:text-foreground disabled:opacity-50"
              aria-label="Remove image"
            >
              <X className="size-3.5" />
            </button>
          </div>
        ) : null}
        <div className="flex items-end gap-2">
          <input
            ref={fileInputRef}
            type="file"
            accept={ACCEPTED_IMAGE_TYPES}
            className="hidden"
            onChange={handlePickImage}
            disabled={isSending}
          />
          <Button
            type="button"
            variant="outline"
            size="icon"
            onClick={() => fileInputRef.current?.click()}
            disabled={isSending}
            aria-label="Attach image"
            className="shrink-0"
          >
            <ImagePlus className="size-4" />
          </Button>
          <Textarea
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault()
                handleSend()
              }
            }}
            placeholder={
              pendingImage
                ? 'Add a caption (optional)…'
                : 'Message the buyer and seller as an admin…'
            }
            rows={2}
            className="min-h-[60px] flex-1 resize-none"
            disabled={isSending}
          />
          <Button
            onClick={handleSend}
            disabled={!canSend}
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
  const hasImage = !!message.image_url
  const hasText = !!message.content && message.content.trim().length > 0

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
        {hasImage ? (
          <a
            href={message.image_url ?? '#'}
            target="_blank"
            rel="noreferrer"
            className="block overflow-hidden rounded-md border bg-muted"
          >
            <Image
              src={message.image_url!}
              alt={hasText ? message.content! : 'Chat image'}
              width={320}
              height={320}
              unoptimized
              className="max-h-72 w-auto max-w-full object-cover"
            />
          </a>
        ) : null}
        {hasText ? (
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
        ) : null}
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
