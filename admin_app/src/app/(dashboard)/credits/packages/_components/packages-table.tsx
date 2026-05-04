'use client'

import { useState, useTransition } from 'react'
import { toast } from 'sonner'
import { Trash2 } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from '@/components/ui/alert-dialog'
import type { CreditPackage } from '@/types/credits.types'
import { deleteCreditPackage } from '../actions'
import { PackageFormDialog } from './package-form-dialog'

export function PackagesTable({ packages }: { packages: CreditPackage[] }) {
  return (
    <div className="rounded-md border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Name</TableHead>
            <TableHead>Burmese</TableHead>
            <TableHead className="text-right">Credits</TableHead>
            <TableHead className="text-right">Bonus</TableHead>
            <TableHead className="text-right">Price</TableHead>
            <TableHead className="text-right">Sort</TableHead>
            <TableHead>Status</TableHead>
            <TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {packages.length === 0 ? (
            <TableRow>
              <TableCell
                colSpan={8}
                className="h-24 text-center text-muted-foreground"
              >
                No credit packages yet.
              </TableCell>
            </TableRow>
          ) : (
            packages.map((pkg) => (
              <TableRow key={pkg.id}>
                <TableCell className="font-medium">{pkg.name}</TableCell>
                <TableCell>{pkg.name_my}</TableCell>
                <TableCell className="text-right">
                  {pkg.credits.toLocaleString()}
                </TableCell>
                <TableCell className="text-right">
                  {pkg.bonus > 0
                    ? `+${pkg.bonus.toLocaleString()}`
                    : '—'}
                </TableCell>
                <TableCell className="text-right">
                  {pkg.price_mmk.toLocaleString()} MMK
                </TableCell>
                <TableCell className="text-right text-muted-foreground">
                  {pkg.sort_order ?? 0}
                </TableCell>
                <TableCell>
                  {pkg.is_active ? (
                    <Badge variant="outline" className="border-green-500/30 bg-green-500/15 text-green-700 dark:text-green-400">
                      Active
                    </Badge>
                  ) : (
                    <Badge variant="outline" className="text-muted-foreground">
                      Inactive
                    </Badge>
                  )}
                </TableCell>
                <TableCell className="text-right">
                  <div className="flex justify-end gap-1.5">
                    <PackageFormDialog
                      initial={pkg}
                      trigger={
                        <Button size="sm" variant="outline">
                          Edit
                        </Button>
                      }
                    />
                    <DeleteButton id={pkg.id} name={pkg.name} />
                  </div>
                </TableCell>
              </TableRow>
            ))
          )}
        </TableBody>
      </Table>
    </div>
  )
}

function DeleteButton({ id, name }: { id: string; name: string }) {
  const [open, setOpen] = useState(false)
  const [isPending, startTransition] = useTransition()

  const handleDelete = () => {
    startTransition(async () => {
      try {
        await deleteCreditPackage(id)
        toast.success(`Deleted "${name}".`)
        setOpen(false)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Failed to delete.')
      }
    })
  }

  return (
    <AlertDialog open={open} onOpenChange={setOpen}>
      <AlertDialogTrigger asChild>
        <Button size="sm" variant="ghost">
          <Trash2 className="size-4" />
        </Button>
      </AlertDialogTrigger>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>Delete credit package?</AlertDialogTitle>
          <AlertDialogDescription>
            Permanently delete &quot;{name}&quot;. Existing top-up history is
            preserved but the package will no longer be available for purchase.
            Cannot be undone.
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel disabled={isPending}>Cancel</AlertDialogCancel>
          <AlertDialogAction
            onClick={handleDelete}
            disabled={isPending}
            className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
          >
            {isPending ? 'Deleting…' : 'Delete'}
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  )
}
