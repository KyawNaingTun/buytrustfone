'use client'

import Image from 'next/image'
import { useMemo, useState, useTransition } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { format } from 'date-fns'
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
  brandSchema,
  type BrandFormValues,
} from '@/lib/validations/brand.schema'
import { pickTranslation } from '@/lib/i18n/pick-translation'
import { createBrand, deleteBrand, updateBrand } from '../actions'

type BrandTranslation = { lang_code: string; name: string }

export type Brand = {
  id: string
  slug: string
  logo_url: string | null
  sort: number
  created_at: string
  brand_translations: BrandTranslation[] | null
}

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Brand }
  | null

function nameFor(brand: Brand, lang: 'en' | 'my'): string {
  return (
    brand.brand_translations?.find((t) => t.lang_code === lang)?.name ?? ''
  )
}

function displayName(brand: Brand): string {
  return pickTranslation(brand.brand_translations)?.name ?? brand.slug
}

export function BrandsManager({ initialData }: { initialData: Brand[] }) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<Brand | null>(null)
  const [isDeleting, startDelete] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((b) => {
      if (b.slug.toLowerCase().includes(q)) return true
      return (b.brand_translations ?? []).some((t) =>
        t.name.toLowerCase().includes(q),
      )
    })
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteBrand(target.id)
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
          placeholder="Search brands…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="sm:max-w-xs"
        />
        <Button onClick={() => setDialog({ mode: 'create' })} className="gap-1.5">
          <Plus className="size-4" />
          Add brand
        </Button>
      </div>

      <div className="mt-4 rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead className="w-16">Logo</TableHead>
              <TableHead>Name (EN)</TableHead>
              <TableHead>Name (MY)</TableHead>
              <TableHead>Slug</TableHead>
              <TableHead className="w-20">Sort</TableHead>
              <TableHead>Created</TableHead>
              <TableHead className="w-24 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={7}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No brands yet — add your first one.'
                    : 'No brands match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((brand) => {
                const en = nameFor(brand, 'en')
                const my = nameFor(brand, 'my')
                return (
                  <TableRow key={brand.id}>
                    <TableCell>
                      <div className="relative size-10 overflow-hidden rounded-md bg-muted">
                        {brand.logo_url ? (
                          <Image
                            src={brand.logo_url}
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
                      {brand.slug}
                    </TableCell>
                    <TableCell className="tabular-nums text-muted-foreground">
                      {brand.sort}
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {format(new Date(brand.created_at), 'dd MMM yyyy')}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="inline-flex gap-1">
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() =>
                            setDialog({ mode: 'edit', target: brand })
                          }
                        >
                          <Pencil className="size-4" />
                          <span className="sr-only">Edit</span>
                        </Button>
                        <Button
                          size="icon"
                          variant="ghost"
                          onClick={() => setDeleteTarget(brand)}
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

      <BrandFormDialog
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
            <AlertDialogTitle>Delete brand?</AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget ? (
                <>
                  &ldquo;{displayName(deleteTarget)}&rdquo; will be removed. If
                  any devices still reference this brand, the deletion will be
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

function BrandFormDialog({
  state,
  onClose,
}: {
  state: DialogState
  onClose: () => void
}) {
  const isEdit = state?.mode === 'edit'
  const target = isEdit ? state.target : null

  const [isPending, startTransition] = useTransition()
  const form = useForm<BrandFormValues>({
    resolver: zodResolver(brandSchema),
    values: {
      slug: target?.slug ?? '',
      logo_url: target?.logo_url ?? '',
      sort: target?.sort ?? 0,
      name_en: target ? nameFor(target, 'en') : '',
      name_my: target ? nameFor(target, 'my') : '',
    },
  })

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateBrand(target.id, values)
          toast.success(`Updated “${values.name_en}”.`)
        } else {
          await createBrand(values)
          toast.success(`Created “${values.name_en}”.`)
        }
        form.reset({
          slug: '',
          logo_url: '',
          sort: 0,
          name_en: '',
          name_my: '',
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
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>{isEdit ? 'Edit brand' : 'Add brand'}</DialogTitle>
          <DialogDescription>
            {isEdit
              ? 'Update the brand details. Slug is the stable identifier; names per language are translations.'
              : 'Add a new brand. Slug is the stable identifier; provide the English name and optionally a Burmese name.'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="brand-slug">Slug</Label>
            <Input
              id="brand-slug"
              autoFocus
              placeholder="apple"
              disabled={isPending}
              {...form.register('slug')}
            />
            <p className="text-xs text-muted-foreground">
              Lowercase letters, numbers, and hyphens only. Used in URLs and as
              the stable identifier.
            </p>
            {form.formState.errors.slug ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.slug.message}
              </p>
            ) : null}
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="brand-name-en">Name (English)</Label>
              <Input
                id="brand-name-en"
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
              <Label htmlFor="brand-name-my">Name (Burmese)</Label>
              <Input
                id="brand-name-my"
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
            <Label>Logo</Label>
            <ImageUploadField
              value={form.watch('logo_url') ?? null}
              onChange={(url) =>
                form.setValue('logo_url', url ?? '', {
                  shouldDirty: true,
                  shouldValidate: true,
                })
              }
              bucket={StorageBuckets.brands}
              fileNameHint={form.watch('slug') || form.watch('name_en')}
              disabled={isPending}
            />
            {form.formState.errors.logo_url ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.logo_url.message}
              </p>
            ) : null}
          </div>

          <div className="space-y-2">
            <Label htmlFor="brand-sort">Sort order</Label>
            <Input
              id="brand-sort"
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
              {isPending ? 'Saving…' : isEdit ? 'Save changes' : 'Create brand'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
