'use client'

import Image from 'next/image'
import Link from 'next/link'
import { useMemo, useState, useTransition } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { format } from 'date-fns'
import { ExternalLink, Pencil, Plus, Trash2 } from 'lucide-react'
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
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { ImageUploadField } from '@/components/shared/image-upload-field'
import { StorageBuckets } from '@/lib/constants/storage'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import {
  COLLECTION_STYLES,
  COLLECTION_STYLE_LABELS,
  collectionSchema,
  type CollectionFormValues,
  type CollectionStyle,
} from '@/lib/validations/collection.schema'
import { Routes } from '@/lib/constants/routes'
import { pickTranslation } from '@/lib/i18n/pick-translation'
import {
  createCollection,
  deleteCollection,
  updateCollection,
} from '../actions'

type CollectionTranslation = {
  lang_code: string
  name: string
  description: string | null
}

type CollectionDeviceLink = { device_id: string }

export type Collection = {
  id: string
  slug: string
  style: CollectionStyle
  image_url: string | null
  sort: number
  created_at: string
  collection_translations: CollectionTranslation[] | null
  collection_devices: CollectionDeviceLink[] | null
}

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Collection }
  | null

function translationFor(
  collection: Collection,
  lang: 'en' | 'my',
): CollectionTranslation | undefined {
  return collection.collection_translations?.find((t) => t.lang_code === lang)
}

function nameFor(collection: Collection, lang: 'en' | 'my'): string {
  return translationFor(collection, lang)?.name ?? ''
}

function descriptionFor(collection: Collection, lang: 'en' | 'my'): string {
  return translationFor(collection, lang)?.description ?? ''
}

function displayName(collection: Collection): string {
  return (
    pickTranslation(collection.collection_translations)?.name ?? collection.slug
  )
}

export function CollectionsManager({
  initialData,
}: {
  initialData: Collection[]
}) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<Collection | null>(null)
  const [isDeleting, startDelete] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((c) => {
      if (c.slug.toLowerCase().includes(q)) return true
      return (c.collection_translations ?? []).some((t) =>
        t.name.toLowerCase().includes(q),
      )
    })
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteCollection(target.id)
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
          placeholder="Search collections…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="sm:max-w-xs"
        />
        <Button onClick={() => setDialog({ mode: 'create' })} className="gap-1.5">
          <Plus className="size-4" />
          Add collection
        </Button>
      </div>

      <div className="mt-4 rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead className="w-16">Image</TableHead>
              <TableHead>Name (EN)</TableHead>
              <TableHead>Name (MY)</TableHead>
              <TableHead>Slug</TableHead>
              <TableHead>Style</TableHead>
              <TableHead className="w-24 text-right">Devices</TableHead>
              <TableHead className="w-20">Sort</TableHead>
              <TableHead>Created</TableHead>
              <TableHead className="w-32 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={9}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No collections yet — add your first one.'
                    : 'No collections match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((collection) => {
                const en = nameFor(collection, 'en')
                const my = nameFor(collection, 'my')
                const deviceCount = collection.collection_devices?.length ?? 0
                return (
                  <TableRow key={collection.id}>
                    <TableCell>
                      <div className="relative size-10 overflow-hidden rounded-md bg-muted">
                        {collection.image_url ? (
                          <Image
                            src={collection.image_url}
                            alt=""
                            fill
                            sizes="40px"
                            className="object-cover"
                          />
                        ) : null}
                      </div>
                    </TableCell>
                    <TableCell className="font-medium">
                      {en || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell>
                      {my || <span className="text-muted-foreground">—</span>}
                    </TableCell>
                    <TableCell className="font-mono text-xs text-muted-foreground">
                      {collection.slug}
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {COLLECTION_STYLE_LABELS[collection.style]}
                    </TableCell>
                    <TableCell className="text-right tabular-nums">
                      {deviceCount}
                    </TableCell>
                    <TableCell className="tabular-nums text-muted-foreground">
                      {collection.sort}
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {format(new Date(collection.created_at), 'dd MMM yyyy')}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="inline-flex gap-1">
                        <Button asChild size="icon" variant="ghost">
                          <Link
                            href={Routes.collection(collection.id)}
                            aria-label="Manage devices"
                          >
                            <ExternalLink className="size-4" />
                          </Link>
                        </Button>
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() =>
                            setDialog({ mode: 'edit', target: collection })
                          }
                        >
                          <Pencil className="size-4" />
                          <span className="sr-only">Edit</span>
                        </Button>
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() => setDeleteTarget(collection)}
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

      <CollectionFormDialog state={dialog} onClose={() => setDialog(null)} />

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(open) => {
          if (!open && !isDeleting) setDeleteTarget(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete collection?</AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget ? (
                <>
                  &ldquo;{displayName(deleteTarget)}&rdquo; will be removed
                  along with its device assignments. The devices themselves
                  will not be affected.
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

function CollectionFormDialog({
  state,
  onClose,
}: {
  state: DialogState
  onClose: () => void
}) {
  const isEdit = state?.mode === 'edit'
  const target = isEdit ? state.target : null

  const [isPending, startTransition] = useTransition()
  const form = useForm<CollectionFormValues>({
    resolver: zodResolver(collectionSchema),
    values: {
      slug: target?.slug ?? '',
      style: target?.style ?? 'horizontal_listing',
      image_url: target?.image_url ?? '',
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
          await updateCollection(target.id, values)
          toast.success(`Updated “${values.name_en}”.`)
        } else {
          await createCollection(values)
          toast.success(`Created “${values.name_en}”.`)
        }
        form.reset({
          slug: '',
          style: 'horizontal_listing',
          image_url: '',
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
            {isEdit ? 'Edit collection' : 'Add collection'}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? 'Update collection details. Manage which devices belong to it from the detail page.'
              : 'Create a new curated collection. After saving, open it to add devices.'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="collection-slug">Slug</Label>
            <Input
              id="collection-slug"
              autoFocus
              placeholder="featured-this-week"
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

          <div className="space-y-2">
            <Label htmlFor="collection-style">Style</Label>
            <Select
              value={form.watch('style')}
              onValueChange={(value) =>
                form.setValue('style', value as CollectionStyle, {
                  shouldDirty: true,
                  shouldValidate: true,
                })
              }
              disabled={isPending}
            >
              <SelectTrigger id="collection-style">
                <SelectValue placeholder="Select a style" />
              </SelectTrigger>
              <SelectContent>
                {COLLECTION_STYLES.map((style) => (
                  <SelectItem key={style} value={style}>
                    {COLLECTION_STYLE_LABELS[style]}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
            <p className="text-xs text-muted-foreground">
              Controls how this collection is rendered in the marketplace feed.
            </p>
            {form.formState.errors.style ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.style.message}
              </p>
            ) : null}
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="collection-name-en">Name (English)</Label>
              <Input
                id="collection-name-en"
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
              <Label htmlFor="collection-name-my">Name (Burmese)</Label>
              <Input
                id="collection-name-my"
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
              <Label htmlFor="collection-desc-en">Description (English)</Label>
              <Textarea
                id="collection-desc-en"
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
              <Label htmlFor="collection-desc-my">Description (Burmese)</Label>
              <Textarea
                id="collection-desc-my"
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
            <Label>Cover image</Label>
            <ImageUploadField
              value={form.watch('image_url') ?? null}
              onChange={(url) =>
                form.setValue('image_url', url ?? '', {
                  shouldDirty: true,
                  shouldValidate: true,
                })
              }
              bucket={StorageBuckets.collections}
              fileNameHint={form.watch('slug') || form.watch('name_en')}
              disabled={isPending}
            />
            {form.formState.errors.image_url ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.image_url.message}
              </p>
            ) : null}
          </div>

          <div className="space-y-2">
            <Label htmlFor="collection-sort">Sort order</Label>
            <Input
              id="collection-sort"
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
                  : 'Create collection'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
