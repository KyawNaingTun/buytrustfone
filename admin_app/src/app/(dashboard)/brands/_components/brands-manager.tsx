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
import { createBrand, deleteBrand, updateBrand } from '../actions'

export type Brand = {
  id: string
  name: string
  logo_url: string | null
  created_at: string
}

type DialogState =
  | { mode: 'create' }
  | { mode: 'edit'; target: Brand }
  | null

export function BrandsManager({ initialData }: { initialData: Brand[] }) {
  const [search, setSearch] = useState('')
  const [dialog, setDialog] = useState<DialogState>(null)
  const [deleteTarget, setDeleteTarget] = useState<Brand | null>(null)
  const [isDeleting, startDelete] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((b) => b.name.toLowerCase().includes(q))
  }, [initialData, search])

  const confirmDelete = () => {
    if (!deleteTarget) return
    const target = deleteTarget
    startDelete(async () => {
      try {
        await deleteBrand(target.id)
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
              <TableHead>Name</TableHead>
              <TableHead>Created</TableHead>
              <TableHead className="w-24 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filtered.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={4}
                  className="h-24 text-center text-muted-foreground"
                >
                  {initialData.length === 0
                    ? 'No brands yet — add your first one.'
                    : 'No brands match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((brand) => (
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
                  <TableCell className="font-medium">{brand.name}</TableCell>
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
              ))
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
                  &ldquo;{deleteTarget.name}&rdquo; will be removed. If any
                  devices still reference this brand, the deletion will be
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
      name: target?.name ?? '',
      logo_url: target?.logo_url ?? '',
    },
  })

  const onSubmit = form.handleSubmit((values) => {
    startTransition(async () => {
      try {
        if (isEdit && target) {
          await updateBrand(target.id, values)
          toast.success(`Updated “${values.name}”.`)
        } else {
          await createBrand(values)
          toast.success(`Created “${values.name}”.`)
        }
        form.reset({ name: '', logo_url: '' })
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
              ? 'Update the brand details.'
              : 'Add a new brand that sellers can use for their listings.'}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={onSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="brand-name">Name</Label>
            <Input
              id="brand-name"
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

          <div className="space-y-2">
            <Label htmlFor="brand-logo">Logo URL</Label>
            <Input
              id="brand-logo"
              type="url"
              placeholder="https://…"
              disabled={isPending}
              {...form.register('logo_url')}
            />
            {form.formState.errors.logo_url ? (
              <p className="text-sm text-destructive">
                {form.formState.errors.logo_url.message}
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
