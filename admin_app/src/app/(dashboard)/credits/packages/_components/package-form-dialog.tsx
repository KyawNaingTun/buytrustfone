'use client'

import { useState, useTransition } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { toast } from 'sonner'
import { Plus, Pencil } from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import {
  creditPackageSchema,
  type CreditPackageFormValues,
} from '@/lib/validations/credit-package.schema'
import type { CreditPackage } from '@/types/credits.types'
import {
  createCreditPackage,
  updateCreditPackage,
} from '../actions'

interface Props {
  initial?: CreditPackage
  trigger?: React.ReactNode
}

const DEFAULTS: CreditPackageFormValues = {
  name: '',
  name_my: '',
  credits: 100,
  bonus: 0,
  price_mmk: 1000,
  is_active: true,
  sort_order: 0,
}

export function PackageFormDialog({ initial, trigger }: Props) {
  const [open, setOpen] = useState(false)
  const [isPending, startTransition] = useTransition()
  const isEdit = Boolean(initial)

  const form = useForm<CreditPackageFormValues>({
    resolver: zodResolver(creditPackageSchema),
    defaultValues: initial
      ? {
          name: initial.name,
          name_my: initial.name_my,
          credits: initial.credits,
          bonus: initial.bonus,
          price_mmk: initial.price_mmk,
          is_active: initial.is_active,
          sort_order: initial.sort_order ?? 0,
        }
      : DEFAULTS,
  })

  const onSubmit = (values: CreditPackageFormValues) => {
    startTransition(async () => {
      try {
        if (isEdit && initial) {
          await updateCreditPackage(initial.id, values)
          toast.success('Package updated.')
        } else {
          await createCreditPackage(values)
          toast.success('Package created.')
          form.reset(DEFAULTS)
        }
        setOpen(false)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Failed.')
      }
    })
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        {trigger ?? (
          <Button className="gap-1.5">
            {isEdit ? (
              <Pencil className="size-4" />
            ) : (
              <Plus className="size-4" />
            )}
            {isEdit ? 'Edit' : 'New package'}
          </Button>
        )}
      </DialogTrigger>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>
            {isEdit ? 'Edit package' : 'New credit package'}
          </DialogTitle>
          <DialogDescription>
            Sold to users for top-ups. Bonus credits are awarded on top of the
            base credits.
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-1.5">
              <Label htmlFor="name">Name (English)</Label>
              <Input id="name" {...form.register('name')} />
              {form.formState.errors.name && (
                <p className="text-xs text-red-600">
                  {form.formState.errors.name.message}
                </p>
              )}
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="name_my">Name (Burmese)</Label>
              <Input id="name_my" {...form.register('name_my')} />
              {form.formState.errors.name_my && (
                <p className="text-xs text-red-600">
                  {form.formState.errors.name_my.message}
                </p>
              )}
            </div>
          </div>
          <div className="grid grid-cols-3 gap-3">
            <div className="space-y-1.5">
              <Label htmlFor="credits">Credits</Label>
              <Input
                id="credits"
                type="number"
                min={1}
                {...form.register('credits', { valueAsNumber: true })}
              />
              {form.formState.errors.credits && (
                <p className="text-xs text-red-600">
                  {form.formState.errors.credits.message}
                </p>
              )}
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="bonus">Bonus</Label>
              <Input
                id="bonus"
                type="number"
                min={0}
                {...form.register('bonus', { valueAsNumber: true })}
              />
              {form.formState.errors.bonus && (
                <p className="text-xs text-red-600">
                  {form.formState.errors.bonus.message}
                </p>
              )}
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="price_mmk">Price (MMK)</Label>
              <Input
                id="price_mmk"
                type="number"
                min={1}
                {...form.register('price_mmk', { valueAsNumber: true })}
              />
              {form.formState.errors.price_mmk && (
                <p className="text-xs text-red-600">
                  {form.formState.errors.price_mmk.message}
                </p>
              )}
            </div>
          </div>
          <div className="flex items-center justify-between gap-3">
            <div className="space-y-1.5">
              <Label htmlFor="sort_order">Sort order</Label>
              <Input
                id="sort_order"
                type="number"
                min={0}
                className="w-24"
                {...form.register('sort_order', { valueAsNumber: true })}
              />
            </div>
            <label className="flex items-center gap-2">
              <Switch
                checked={form.watch('is_active')}
                onCheckedChange={(v) => form.setValue('is_active', v)}
              />
              <span className="text-sm">Active</span>
            </label>
          </div>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => setOpen(false)}
              disabled={isPending}
            >
              Cancel
            </Button>
            <Button type="submit" disabled={isPending}>
              {isPending ? 'Saving…' : isEdit ? 'Save changes' : 'Create'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  )
}
