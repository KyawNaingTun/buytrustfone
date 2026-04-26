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
  categorySchema,
  type CategoryFormValues,
} from '@/lib/validations/category.schema'
import { pickTranslation } from '@/lib/i18n/pick-translation'
import {
  createCategory,
  deleteCategory,
  updateCategory,
} from '../actions'

type CategoryTranslation = { lang_code: string; name: string }

export type Category = {
  id: string
  slug: string
  sort: number
  category_translations: CategoryTranslation[] | null
}

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Category }
  | null

function nameFor(category: Category, lang: 'en' | 'my'): string {
  return (
    category.category_translations?.find((t) => t.lang_code === lang)?.name ??
    ''
  )
}

function displayName(category: Category): string {
  return pickTranslation(category.category_translations)?.name ?? category.slug
}

export function CategoriesManager({
  initialData,
}: {
  initialData: Category[]
}) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<Category | null>(null)
  const [isDeleting, startDelete] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((c) => {
      if (c.slug.toLowerCase().includes(q)) return true
      return (c.category_translations ?? []).some((t) =>
        t.name.toLowerCase().includes(q),
      )
    })
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteCategory(target.id)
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
          placeholder="Search categories…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="sm:max-w-xs"
        />
        <Button onClick={() => setDialog({ mode: 'create' })} className="gap-1.5">
          <Plus className="size-4" />
          Add category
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
                    ? 'No categories yet — add your first one.'
                    : 'No categories match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((category) => {
                const en = nameFor(category, 'en')
                const my = nameFor(category, 'my')
                return (
                  <TableRow key={category.id}>
                    <TableCell className="font-medium">
                      {en || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell>
                      {my || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell className="font-mono text-xs text-muted-foreground">
                      {category.slug}
                    </TableCell>
                    <TableCell className="tabular-nums text-muted-foreground">
                      {category.sort}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="inline-flex gap-1">
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() =>
                            setDialog({ mode: 'edit', target: category })
                          }
                        >
                          <Pencil className="size-4" />
                          <span className="sr-only">Edit</span>
                        </Button>
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() => setDeleteTarget(category)}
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

      <CategoryFormDialog state={dialog} onClose={() => setDialog(null)} />

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(open) => {
          if (!open && !isDeleting) setDeleteTarget(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete category?</AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget ? (
                <>
                  &ldquo;{displayName(deleteTarget)}&rdquo; will be removed. If
                  any devices still reference this category, the deletion will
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

function CategoryFormDialog({
  state,
  onClose,
}: {
  state: DialogState
  onClose: () => void
}) {
  const isEdit = state?.mode === 'edit'
  const target = isEdit ? state.target : null

  const [isPending, startTransition] = useTransition()
  const form = useForm<CategoryFormValues>({
    resolver: zodResolver(categorySchema),
    values: {
      slug: target?.slug ?? '',
      sort: target?.sort ?? 0,
      name_en: target ? nameFor(target, 'en') : '',
      name_my: target ? nameFor(target, 'my') : '',
    },
  })

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateCategory(target.id, values)
          toast.success(`Updated “${values.name_en}”.`)
        } else {
          await createCategory(values)
          toast.success(`Created “${values.name_en}”.`)
        }
        form.reset({ slug: '', sort: 0, name_en: '', name_my: '' })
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
            {isEdit ? 'Edit category' : 'Add category'}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? 'Update the category. Slug is the stable identifier; names per language are translations.'
              : 'Add a new category. Slug is the stable identifier; provide the English name and optionally a Burmese name.'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="category-slug">Slug</Label>
            <Input
              id="category-slug"
              autoFocus
              placeholder="smartphone"
              disabled={isPending}
              {...form.register('slug')}
            />
            <p className="text-xs text-muted-foreground">
              Lowercase letters, numbers, and hyphens only.
            </p>
            {form.formState.errors.slug ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.slug.message}
              </p>
            ) : null}
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="category-name-en">Name (English)</Label>
              <Input
                id="category-name-en"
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
              <Label htmlFor="category-name-my">Name (Burmese)</Label>
              <Input
                id="category-name-my"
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

          <div className="space-y-2">
            <Label htmlFor="category-sort">Sort order</Label>
            <Input
              id="category-sort"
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
                  : 'Create category'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
