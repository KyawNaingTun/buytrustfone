'use client'

import { useMemo, useState, useTransition } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { Pencil, Plus, Trash2 } from 'lucide-react'
import { toast } from 'sonner'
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
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import {
  conditionSchema,
  type ConditionFormValues,
} from '@/lib/validations/condition.schema'
import {
  createCondition,
  deleteCondition,
  updateCondition,
} from '../actions'

export type Condition = { id: string; name: string }

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Condition }
  | null

export function ConditionsManager({
  initialData,
}: {
  initialData: Condition[]
}) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<Condition | null>(null)
  const [isDeleting, startDelete] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((c) => c.name.toLowerCase().includes(q))
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteCondition(target.id)
        toast.success(`Deleted “${target.name}”.`)
        setDeleteTarget(null)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Delete failed.')
      }
    })
  }

  return (
    <>
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <Input
          placeholder="Search conditions…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="sm:max-w-xs"
        />
        <Button onClick={() => setDialog({ mode: 'create' })} className="gap-1.5">
          <Plus className="size-4" />
          Add condition
        </Button>
      </div>

      <div className="mt-4 rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Name</TableHead>
              <TableHead className="w-24 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={2}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No conditions yet — add your first one.'
                    : 'No conditions match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((condition) => (
                <TableRow key={condition.id}>
                  <TableCell className="font-medium">
                    {condition.name}
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex gap-1">
                      <Button
                        size="icon"
                        variant="ghost"
                        onClick={() =>
                          setDialog({ mode: 'edit', target: condition })
                        }
                      >
                        <Pencil className="size-4" />
                        <span className="sr-only">Edit</span>
                      </Button>
                      <Button
                        size="icon"
                        variant="ghost"
                        onClick={() => setDeleteTarget(condition)}
                      >
                        <Trash2 className="size-4" />
                        <span className="sr-only">Delete</span>
                      </Button>
                    </div>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <ConditionFormDialog state={dialog} onClose={() => setDialog(null)} />

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(open) => {
          if (!open && !isDeleting) setDeleteTarget(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete condition?</AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget ? (
                <>
                  &ldquo;{deleteTarget.name}&rdquo; will be removed. If any
                  devices still reference this condition, the deletion will be
                  blocked.
                </>
              ) : null}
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
    </>
  )
}

function ConditionFormDialog({
  state,
  onClose,
}: {
  state: DialogState
  onClose: () => void
}) {
  const isEdit = state?.mode === 'edit'
  const target = isEdit ? state.target : null

  const [isPending, startTransition] = useTransition()
  const form = useForm<ConditionFormValues>({
    resolver: zodResolver(conditionSchema),
    values: { name: target?.name ?? '' },
  })

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateCondition(target.id, values)
          toast.success(`Updated “${values.name}”.`)
        } else {
          await createCondition(values)
          toast.success(`Created “${values.name}”.`)
        }
        form.reset({ name: '' })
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
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? 'Edit condition' : 'Add condition'}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? 'Rename this condition.'
              : 'Add a new condition (e.g. “Like New”, “Fair”).'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="condition-name">Name</Label>
            <Input
              id="condition-name"
              autoFocus
              disabled={isPending}
              {...form.register('name')}
            />
            {form.formState.errors.name ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.name.message}
              </p>
            ) : null}
          </div>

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
                  : 'Create condition'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
