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
import { Textarea } from '@/components/ui/textarea'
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
import { pickTranslation } from '@/lib/i18n/pick-translation'
import {
  createCondition,
  deleteCondition,
  updateCondition,
} from '../actions'

type ConditionTranslation = {
  lang_code: string
  name: string
  description: string | null
}

export type Condition = {
  id: string
  slug: string
  sort: number
  condition_translations: ConditionTranslation[] | null
}

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Condition }
  | null

function translationFor(
  condition: Condition,
  lang: 'en' | 'my',
): ConditionTranslation | undefined {
  return condition.condition_translations?.find((t) => t.lang_code === lang)
}

function nameFor(condition: Condition, lang: 'en' | 'my'): string {
  return translationFor(condition, lang)?.name ?? ''
}

function descriptionFor(condition: Condition, lang: 'en' | 'my'): string {
  return translationFor(condition, lang)?.description ?? ''
}

function displayName(condition: Condition): string {
  return pickTranslation(condition.condition_translations)?.name ?? condition.slug
}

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
    return initialData.filter((c) => {
      if (c.slug.toLowerCase().includes(q)) return true
      return (c.condition_translations ?? []).some((t) =>
        t.name.toLowerCase().includes(q),
      )
    })
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteCondition(target.id)
        toast.success(`Deleted “${displayName(target)}”.`)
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
              <TableHead>Name (EN)</TableHead>
              <TableHead>Name (MY)</TableHead>
              <TableHead>Slug</TableHead>
              <TableHead className="w-20">Sort</TableHead>
              <TableHead className="w-24 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={5}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No conditions yet — add your first one.'
                    : 'No conditions match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((condition) => {
                const en = nameFor(condition, 'en')
                const my = nameFor(condition, 'my')
                return (
                  <TableRow key={condition.id}>
                    <TableCell className="font-medium">
                      {en || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell>
                      {my || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell className="font-mono text-xs text-muted-foreground">
                      {condition.slug}
                    </TableCell>
                    <TableCell className="tabular-nums text-muted-foreground">
                      {condition.sort}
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
                )
              })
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
                  &ldquo;{displayName(deleteTarget)}&rdquo; will be removed. If
                  any devices still reference this condition, the deletion will
                  be blocked.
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
    values: {
      slug: target?.slug ?? '',
      sort: target?.sort ?? 0,
      name_en: target ? nameFor(target, 'en') : '',
      name_my: target ? nameFor(target, 'my') : '',
      description_en: target ? descriptionFor(target, 'en') : '',
      description_my: target ? descriptionFor(target, 'my') : '',
    },
  })

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateCondition(target.id, values)
          toast.success(`Updated “${values.name_en}”.`)
        } else {
          await createCondition(values)
          toast.success(`Created “${values.name_en}”.`)
        }
        form.reset({
          slug: '',
          sort: 0,
          name_en: '',
          name_my: '',
          description_en: '',
          description_my: '',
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
            {isEdit ? 'Edit condition' : 'Add condition'}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? 'Update the condition. Slug is the stable identifier; names and descriptions are translations.'
              : 'Add a new condition. Slug is the stable identifier; provide the English name (and description) and optionally Burmese translations.'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="condition-slug">Slug</Label>
            <Input
              id="condition-slug"
              autoFocus
              placeholder="like_new"
              disabled={isPending}
              {...form.register('slug')}
            />
            <p className="text-xs text-muted-foreground">
              Lowercase letters, numbers, and underscores only.
            </p>
            {form.formState.errors.slug ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.slug.message}
              </p>
            ) : null}
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="condition-name-en">Name (English)</Label>
              <Input
                id="condition-name-en"
                disabled={isPending}
                {...form.register('name_en')}
              />
              {form.formState.errors.name_en ? (
                <p className="text-sm text-destructive">
                  {form.formState.errors.name_en.message}
                </p>
              ) : null}
            </div>

            <div className="space-y-2">
              <Label htmlFor="condition-name-my">Name (Burmese)</Label>
              <Input
                id="condition-name-my"
                disabled={isPending}
                {...form.register('name_my')}
              />
              {form.formState.errors.name_my ? (
                <p className="text-sm text-destructive">
                  {form.formState.errors.name_my.message}
                </p>
              ) : null}
            </div>
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="condition-desc-en">Description (English)</Label>
              <Textarea
                id="condition-desc-en"
                rows={3}
                disabled={isPending}
                {...form.register('description_en')}
              />
              {form.formState.errors.description_en ? (
                <p className="text-sm text-destructive">
                  {form.formState.errors.description_en.message}
                </p>
              ) : null}
            </div>

            <div className="space-y-2">
              <Label htmlFor="condition-desc-my">Description (Burmese)</Label>
              <Textarea
                id="condition-desc-my"
                rows={3}
                disabled={isPending}
                {...form.register('description_my')}
              />
              {form.formState.errors.description_my ? (
                <p className="text-sm text-destructive">
                  {form.formState.errors.description_my.message}
                </p>
              ) : null}
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="condition-sort">Sort order</Label>
            <Input
              id="condition-sort"
              type="number"
              inputMode="numeric"
              min={0}
              step={1}
              disabled={isPending}
              {...form.register('sort', { valueAsNumber: true })}
            />
            <p className="text-xs text-muted-foreground">
              Lower numbers appear first. Defaults to 0.
            </p>
            {form.formState.errors.sort ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.sort.message}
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
