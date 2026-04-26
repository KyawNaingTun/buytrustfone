'use client'

import { useMemo, useState, useTransition } from 'react'
import Image from 'next/image'
import Link from 'next/link'
import {
  ArrowDown,
  ArrowUp,
  Check,
  ExternalLink,
  Plus,
  Trash2,
} from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { Checkbox } from '@/components/ui/checkbox'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import { Routes } from '@/lib/constants/routes'
import {
  addDevicesToCollection,
  removeDeviceFromCollection,
  reorderCollectionDevices,
} from '../../actions'

export type AssignedDevice = {
  id: string
  title: string
  price: number
  status: string
  sort: number
  brand: string | null
  thumbnail: string | null
}

export type CandidateDevice = {
  id: string
  title: string
  price: number
  status: string
  brand: string | null
}

function formatCurrency(value: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0,
  }).format(value)
}

export function CollectionDevicesManager({
  collectionId,
  assigned,
  candidates,
}: {
  collectionId: string
  assigned: AssignedDevice[]
  candidates: CandidateDevice[]
}) {
  const [pickerOpen, setPickerOpen] = useState(false)
  const [removeTarget, setRemoveTarget] = useState<AssignedDevice | null>(null)
  const [pending, startTransition] = useTransition()

  const moveUp = (index: number) => {
    if (index === 0) return
    const next = [...assigned]
    ;[next[index - 1], next[index]] = [next[index], next[index - 1]]
    persistOrder(next.map((d) => d.id))
  }

  const moveDown = (index: number) => {
    if (index >= assigned.length - 1) return
    const next = [...assigned]
    ;[next[index], next[index + 1]] = [next[index + 1], next[index]]
    persistOrder(next.map((d) => d.id))
  }

  const persistOrder = (ids: string[]) => {
    startTransition(async () => {
      try {
        await reorderCollectionDevices(collectionId, ids)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Reorder failed.')
      }
    })
  }

  const removeDevice = () => {
    if (!removeTarget) return
    const target = removeTarget
    startTransition(async () => {
      try {
        await removeDeviceFromCollection(collectionId, target.id)
        toast.success(`Removed “${target.title}” from this collection.`)
        setRemoveTarget(null)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Remove failed.')
      }
    })
  }

  return (
    <>
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-lg font-semibold">
            Devices in this collection ({assigned.length})
          </h2>
          <p className="text-sm text-muted-foreground">
            Use the arrows to reorder. Lower position appears first.
          </p>
        </div>
        <Button onClick={() => setPickerOpen(true)} className="gap-1.5">
          <Plus className="size-4" />
          Add devices
        </Button>
      </div>

      <div className="rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead className="w-16">Image</TableHead>
              <TableHead>Title</TableHead>
              <TableHead>Brand</TableHead>
              <TableHead>Price</TableHead>
              <TableHead>Status</TableHead>
              <TableHead className="w-32 text-right">Order</TableHead>
              <TableHead className="w-24 text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {assigned.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={7}
                  className="h-24 text-center text-muted-foreground"
                >
                  No devices yet. Click “Add devices” to attach some.
                </TableCell>
              </TableRow>
            ) : (
              assigned.map((device, index) => (
                <TableRow key={device.id}>
                  <TableCell>
                    <div className="relative size-10 overflow-hidden rounded-md bg-muted">
                      {device.thumbnail ? (
                        <Image
                          src={device.thumbnail}
                          alt=""
                          fill
                          sizes="40px"
                          className="object-cover"
                        />
                      ) : null}
                    </div>
                  </TableCell>
                  <TableCell className="font-medium">
                    <Link
                      href={Routes.device(device.id)}
                      className="inline-flex items-center gap-1 hover:underline"
                    >
                      {device.title}
                      <ExternalLink className="size-3" />
                    </Link>
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {device.brand ?? '—'}
                  </TableCell>
                  <TableCell>{formatCurrency(device.price)}</TableCell>
                  <TableCell className="text-muted-foreground">
                    {device.status}
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex gap-1">
                      <Button
                        size="icon"
                        variant="ghost"
                        disabled={pending || index === 0}
                        onClick={() => moveUp(index)}
                        aria-label="Move up"
                      >
                        <ArrowUp className="size-4" />
                      </Button>
                      <Button
                        size="icon"
                        variant="ghost"
                        disabled={pending || index === assigned.length - 1}
                        onClick={() => moveDown(index)}
                        aria-label="Move down"
                      >
                        <ArrowDown className="size-4" />
                      </Button>
                    </div>
                  </TableCell>
                  <TableCell className="text-right">
                    <Button
                      size="icon"
                      variant="ghost"
                      disabled={pending}
                      onClick={() => setRemoveTarget(device)}
                      aria-label="Remove from collection"
                    >
                      <Trash2 className="size-4" />
                    </Button>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <DevicePickerDialog
        open={pickerOpen}
        onOpenChange={setPickerOpen}
        collectionId={collectionId}
        candidates={candidates}
      />

      <Dialog
        open={removeTarget !== null}
        onOpenChange={(open) => {
          if (!open && !pending) setRemoveTarget(null)
        }}
      >
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Remove device?</DialogTitle>
            <DialogDescription>
              {removeTarget ? (
                <>
                  &ldquo;{removeTarget.title}&rdquo; will be removed from this
                  collection. The device itself is not deleted.
                </>
              ) : null}
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              disabled={pending}
              onClick={() => setRemoveTarget(null)}
            >
              Cancel
            </Button>
            <Button
              type="button"
              variant="destructive"
              disabled={pending}
              onClick={removeDevice}
            >
              {pending ? 'Removing…' : 'Remove'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  )
}

function DevicePickerDialog({
  open,
  onOpenChange,
  collectionId,
  candidates,
}: {
  open: boolean
  onOpenChange: (open: boolean) => void
  collectionId: string
  candidates: CandidateDevice[]
}) {
  const [search, setSearch] = useState('')
  const [selected, setSelected] = useState<Set<string>>(new Set())
  const [pending, startTransition] = useTransition()

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return candidates
    return candidates.filter((d) => {
      if (d.title.toLowerCase().includes(q)) return true
      if (d.brand?.toLowerCase().includes(q)) return true
      return false
    })
  }, [candidates, search])

  const toggle = (id: string) => {
    setSelected((prev) => {
      const next = new Set(prev)
      if (next.has(id)) next.delete(id)
      else next.add(id)
      return next
    })
  }

  const submit = () => {
    if (selected.size === 0) return
    const ids = Array.from(selected)
    startTransition(async () => {
      try {
        await addDevicesToCollection(collectionId, ids)
        toast.success(
          `Added ${ids.length} device${ids.length === 1 ? '' : 's'}.`,
        )
        setSelected(new Set())
        setSearch('')
        onOpenChange(false)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Failed to add.')
      }
    })
  }

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!pending) onOpenChange(next)
      }}
    >
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>Add devices to collection</DialogTitle>
          <DialogDescription>
            Pick devices from the marketplace catalog. Already-attached devices
            are hidden.
          </DialogDescription>
        </DialogHeader>

        <Input
          placeholder="Search by title or brand…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />

        <div className="max-h-[420px] overflow-auto rounded-md border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead className="w-10" />
                <TableHead>Title</TableHead>
                <TableHead>Brand</TableHead>
                <TableHead>Price</TableHead>
                <TableHead>Status</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {filtered.length === 0 ? (
                <TableRow>
                  <TableCell
                    colSpan={5}
                    className="h-20 text-center text-muted-foreground"
                  >
                    {candidates.length === 0
                      ? 'All devices are already attached.'
                      : 'No devices match your search.'}
                  </TableCell>
                </TableRow>
              ) : (
                filtered.map((device) => (
                  <TableRow
                    key={device.id}
                    className="cursor-pointer"
                    onClick={() => toggle(device.id)}
                  >
                    <TableCell>
                      <Checkbox
                        checked={selected.has(device.id)}
                        onCheckedChange={() => toggle(device.id)}
                        aria-label={`Select ${device.title}`}
                      />
                    </TableCell>
                    <TableCell className="font-medium">
                      {device.title}
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {device.brand ?? '—'}
                    </TableCell>
                    <TableCell>{formatCurrency(device.price)}</TableCell>
                    <TableCell className="text-muted-foreground">
                      {device.status}
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>

        <DialogFooter className="flex-row items-center justify-between gap-2 sm:flex-row">
          <p className="text-sm text-muted-foreground">
            {selected.size} selected
          </p>
          <div className="flex gap-2">
            <Button
              type="button"
              variant="outline"
              disabled={pending}
              onClick={() => onOpenChange(false)}
            >
              Cancel
            </Button>
            <Button
              type="button"
              disabled={pending || selected.size === 0}
              onClick={submit}
              className="gap-1.5"
            >
              <Check className="size-4" />
              {pending
                ? 'Adding…'
                : `Add ${selected.size || ''} device${selected.size === 1 ? '' : 's'}`}
            </Button>
          </div>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
