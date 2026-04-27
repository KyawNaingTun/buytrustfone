'use client'

import { useMemo, useState, useTransition } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { format } from 'date-fns'
import { Pencil, Plus, Send, Trash2 } from 'lucide-react'
import { toast } from 'sonner'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'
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
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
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
  newsNotificationSchema,
  type NewsActionType,
  type NewsNotificationFormValues,
  type NewsTarget,
} from '@/lib/validations/news-notification.schema'
import type { NewsNotification } from '@/types/news-notification.types'
import {
  createNewsNotification,
  deleteNewsNotification,
  sendNewsNotification,
  updateNewsNotification,
} from '../actions'

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: NewsNotification }
  | null

const TARGET_LABELS: Record<NewsTarget, string> = {
  all: 'All users',
  buyers: 'Buyers',
  sellers: 'Sellers',
}

const ACTION_LABELS: Record<NewsActionType, string> = {
  none: 'None',
  external_url: 'External URL',
  deep_link: 'Deep link',
}

export function NewsNotificationsManager({
  initialData,
}: {
  initialData: NewsNotification[]
}) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<NewsNotification | null>(null)
  const [sendTarget, setSendTarget] = useState<NewsNotification | null>(null)
  const [isDeleting, startDelete] = useTransition()
  const [isSending, startSend] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter(
      (n) =>
        n.title.toLowerCase().includes(q) ||
        n.body.toLowerCase().includes(q),
    )
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteNewsNotification(target.id)
        toast.success(`Deleted "${target.title}".`)
        setDeleteTarget(null)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Delete failed.')
      }
    })
  }

  const confirmSend = () => {
    if (!sendTarget) return
    const target = sendTarget
    startSend(async () => {
      try {
        await sendNewsNotification(target.id)
        toast.success(`Sent "${target.title}" to recipients.`)
        setSendTarget(null)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Send failed.')
      }
    })
  }

  return (
    <>
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <Input
          placeholder="Search notifications…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="sm:max-w-xs"
        />
        <Button onClick={() => setDialog({ mode: 'create' })} className="gap-1.5">
          <Plus className="size-4" />
          New notification
        </Button>
      </div>

      <div className="mt-4 rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Title</TableHead>
              <TableHead>Target</TableHead>
              <TableHead>Action</TableHead>
              <TableHead>Status</TableHead>
              <TableHead>Created</TableHead>
              <TableHead className="w-32 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={6}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No notifications yet — compose your first one.'
                    : 'No notifications match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((n) => (
                <TableRow key={n.id}>
                  <TableCell className="max-w-md">
                    <div className="font-medium">{n.title}</div>
                    <div className="line-clamp-1 text-xs text-muted-foreground">
                      {n.body}
                    </div>
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {TARGET_LABELS[n.target]}
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {ACTION_LABELS[n.action_type]}
                    {n.action_url ? (
                      <div className="line-clamp-1 text-xs">
                        {n.action_url}
                      </div>
                    ) : null}
                  </TableCell>
                  <TableCell>
                    <Badge
                      variant={n.status === 'sent' ? 'default' : 'secondary'}
                    >
                      {n.status === 'sent' ? 'Sent' : 'Draft'}
                    </Badge>
                    {n.sent_at ? (
                      <div className="mt-1 text-xs text-muted-foreground">
                        {format(new Date(n.sent_at), 'dd MMM yyyy HH:mm')}
                      </div>
                    ) : null}
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {format(new Date(n.created_at), 'dd MMM yyyy')}
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex gap-1">
                      {n.status === 'draft' ? (
                        <>
                          <Button
                            size="icon"
                            variant="ghost"
                            onClick={() => setSendTarget(n)}
                            title="Send now"
                          >
                            <Send className="size-4" />
                            <span className="sr-only">Send</span>
                          </Button>
                          <Button
                            size="icon"
                            variant="ghost"
                            onClick={() =>
                              setDialog({ mode: 'edit', target: n })
                            }
                          >
                            <Pencil className="size-4" />
                            <span className="sr-only">Edit</span>
                          </Button>
                          <Button
                            size="icon"
                            variant="ghost"
                            onClick={() => setDeleteTarget(n)}
                          >
                            <Trash2 className="size-4" />
                            <span className="sr-only">Delete</span>
                          </Button>
                        </>
                      ) : null}
                    </div>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <NewsNotificationFormDialog
        state={dialog}
        onClose={() => setDialog(null)}
      />

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(open) => {
          if (!open && !isDeleting) setDeleteTarget(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete notification?</AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget
                ? `"${deleteTarget.title}" will be removed. This cannot be undone.`
                : ''}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isDeleting}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-white hover:bg-destructive/90"
              disabled={isDeleting}
              onClick={(e) => {
                e.preventDefault()
                confirmDelete()
              }}
            >
              {isDeleting ? 'Deleting…' : 'Delete'}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog
        open={sendTarget !== null}
        onOpenChange={(open) => {
          if (!open && !isSending) setSendTarget(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Send notification?</AlertDialogTitle>
            <AlertDialogDescription>
              {sendTarget
                ? `"${sendTarget.title}" will be sent to ${TARGET_LABELS[sendTarget.target].toLowerCase()}. Once sent it cannot be edited or recalled.`
                : ''}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isSending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={isSending}
              onClick={(e) => {
                e.preventDefault()
                confirmSend()
              }}
            >
              {isSending ? 'Sending…' : 'Send now'}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  )
}

function NewsNotificationFormDialog({
  state,
  onClose,
}: {
  state: DialogState
  onClose: () => void
}) {
  const isEdit = state?.mode === 'edit'
  const target = isEdit ? state.target : null

  const [isPending, startTransition] = useTransition()
  const form = useForm<NewsNotificationFormValues>({
    resolver: zodResolver(newsNotificationSchema),
    values: {
      title: target?.title ?? '',
      body: target?.body ?? '',
      action_type: (target?.action_type ?? 'none') as NewsActionType,
      action_url: target?.action_url ?? '',
      target: (target?.target ?? 'all') as NewsTarget,
    },
  })

  const actionType = form.watch('action_type')

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateNewsNotification(target.id, values)
          toast.success(`Updated "${values.title}".`)
        } else {
          await createNewsNotification(values)
          toast.success(`Created "${values.title}" as draft.`)
        }
        form.reset({
          title: '',
          body: '',
          action_type: 'none',
          action_url: '',
          target: 'all',
        })
        onClose()
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Save failed.')
      }
    })
  })

  return (
    <Dialog
      open={state !== null}
      onOpenChange={(open) => {
        if (!open && !isPending) onClose()
      }}
    >
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? 'Edit notification' : 'New notification'}
          </DialogTitle>
          <DialogDescription>
            Single-language notification. Recipients see the title and body
            exactly as entered.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="news-title">Title</Label>
            <Input
              id="news-title"
              autoFocus
              maxLength={100}
              disabled={isPending}
              {...form.register('title')}
            />
            {form.formState.errors.title ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.title.message}
              </p>
            ) : null}
          </div>

          <div className="space-y-2">
            <Label htmlFor="news-body">Body</Label>
            <Textarea
              id="news-body"
              rows={4}
              maxLength={500}
              disabled={isPending}
              {...form.register('body')}
            />
            {form.formState.errors.body ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.body.message}
              </p>
            ) : null}
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="news-target">Target</Label>
              <Select
                value={form.watch('target')}
                onValueChange={(v) =>
                  form.setValue('target', v as NewsTarget, {
                    shouldValidate: true,
                  })
                }
                disabled={isPending}
              >
                <SelectTrigger id="news-target">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All users</SelectItem>
                  <SelectItem value="buyers">Buyers</SelectItem>
                  <SelectItem value="sellers">Sellers</SelectItem>
                </SelectContent>
              </Select>
            </div>

            <div className="space-y-2">
              <Label htmlFor="news-action-type">Action type</Label>
              <Select
                value={actionType}
                onValueChange={(v) =>
                  form.setValue('action_type', v as NewsActionType, {
                    shouldValidate: true,
                  })
                }
                disabled={isPending}
              >
                <SelectTrigger id="news-action-type">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="none">None</SelectItem>
                  <SelectItem value="external_url">External URL</SelectItem>
                  <SelectItem value="deep_link">Deep link</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          {actionType !== 'none' ? (
            <div className="space-y-2">
              <Label htmlFor="news-action-url">
                {actionType === 'external_url'
                  ? 'External URL'
                  : 'Deep link path'}
              </Label>
              <Input
                id="news-action-url"
                placeholder={
                  actionType === 'external_url'
                    ? 'https://…'
                    : '/devices/abc-123'
                }
                disabled={isPending}
                {...form.register('action_url')}
              />
              {form.formState.errors.action_url ? (
                <p className="text-sm text-destructive">
                  {form.formState.errors.action_url.message}
                </p>
              ) : null}
            </div>
          ) : null}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={onClose}
              disabled={isPending}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={isPending}>
              {isPending
                ? 'Saving…'
                : isEdit
                  ? 'Save changes'
                  : 'Save draft'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
