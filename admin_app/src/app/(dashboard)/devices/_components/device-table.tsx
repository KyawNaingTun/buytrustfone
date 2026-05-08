'use client'

import { useMemo, useState, useTransition } from 'react'
import Link from 'next/link'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import {
  flexRender,
  getCoreRowModel,
  getFilteredRowModel,
  getPaginationRowModel,
  getSortedRowModel,
  useReactTable,
  type ColumnDef,
  type ColumnFiltersState,
  type RowSelectionState,
  type SortingState,
} from '@tanstack/react-table'
import { format } from 'date-fns'
import {
  Check,
  Layers,
  MoreHorizontal,
  RefreshCw,
  Trash2,
  X,
  type LucideIcon,
} from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'
import { pickName } from '@/lib/i18n/pick-translation'
import { Checkbox } from '@/components/ui/checkbox'
import { Input } from '@/components/ui/input'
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
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'
import { Badge } from '@/components/ui/badge'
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
import { Routes } from '@/lib/constants/routes'
import { DEVICE_STATUSES, type DeviceListItem } from '@/types/device.types'
import { DeviceStatusBadge } from './device-status-badge'
import {
  approveDevice,
  deleteDevice,
  rejectDevice,
} from '../[id]/actions'
import { addDevicesToCollection } from '../../collections/actions'

export type CollectionOption = {
  id: string
  slug: string
  name: string
}

type BulkAction = 'approve' | 'reject' | 'delete'

const BULK_LABEL: Record<BulkAction, string> = {
  approve: 'Approve',
  reject: 'Reject',
  delete: 'Delete',
}

function formatCurrency(value: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0,
  }).format(value)
}

function primaryImageUrl(device: DeviceListItem): string | null {
  if (!device.device_images?.length) return null
  const primary = device.device_images.find((img) => img.is_primary)
  return primary?.url ?? device.device_images[0]?.url ?? null
}

export function DeviceTable({
  initialData,
  availableCollections,
}: {
  initialData: DeviceListItem[]
  availableCollections: CollectionOption[]
}) {
  const router = useRouter()
  const [sorting, setSorting] = useState<SortingState>([
    { id: 'created_at', desc: true },
  ])
  const [columnFilters, setColumnFilters] = useState<ColumnFiltersState>([])
  const [rowSelection, setRowSelection] = useState<RowSelectionState>({})
  const [globalFilter, setGlobalFilter] = useState('')
  const [pendingBulk, setPendingBulk] = useState<BulkAction | null>(null)
  const [isPending, startTransition] = useTransition()
  const [isRefreshing, startRefresh] = useTransition()

  const handleRefresh = () => {
    startRefresh(() => {
      router.refresh()
    })
  }

  const columns = useMemo<ColumnDef<DeviceListItem>[]>(
    () => [
      {
        id: 'select',
        header: ({ table }) => (
          <Checkbox
            checked={
              table.getIsAllPageRowsSelected() ||
              (table.getIsSomePageRowsSelected() && 'indeterminate')
            }
            onCheckedChange={(value) =>
              table.toggleAllPageRowsSelected(!!value)
            }
            aria-label="Select all on page"
          />
        ),
        cell: ({ row }) => (
          <Checkbox
            checked={row.getIsSelected()}
            onCheckedChange={(value) => row.toggleSelected(!!value)}
            aria-label="Select row"
          />
        ),
        enableSorting: false,
      },
      {
        id: 'image',
        header: '',
        cell: ({ row }) => {
          const url = primaryImageUrl(row.original)
          return (
            <div className="relative size-10 overflow-hidden rounded-md bg-muted">
              {url ? (
                <Image
                  src={url}
                  alt=""
                  fill
                  sizes="40px"
                  className="object-cover"
                />
              ) : null}
            </div>
          )
        },
        enableSorting: false,
      },
      {
        accessorKey: 'title',
        header: 'Title',
        cell: ({ row }) => (
          <Link
            href={Routes.device(row.original.id)}
            className="font-medium hover:underline"
          >
            {row.original.title}
          </Link>
        ),
      },
      {
        id: 'brand',
        header: 'Brand',
        accessorFn: (row) =>
          row.brand
            ? pickName(row.brand.brand_translations, row.brand.slug)
            : '—',
      },
      {
        accessorKey: 'price',
        header: 'Price',
        cell: ({ row }) => formatCurrency(row.original.price),
      },
      {
        accessorKey: 'status',
        header: 'Status',
        cell: ({ row }) => <DeviceStatusBadge status={row.original.status} />,
        filterFn: (row, id, value) => {
          if (!value || value === 'all') return true
          return row.getValue(id) === value
        },
      },
      {
        id: 'seller',
        header: 'Seller',
        accessorFn: (row) => row.seller?.name ?? '—',
      },
      {
        id: 'location',
        header: 'Location',
        accessorFn: (row) =>
          row.city && row.state
            ? `${row.city.name}, ${row.state.name}`
            : '—',
        cell: ({ row }) => {
          const { country, state, city } = row.original
          if (!city || !state) return <span className="text-muted-foreground">—</span>
          return (
            <span className="text-sm">
              {country?.emoji ? `${country.emoji} ` : ''}
              {city.name}, {state.name}
            </span>
          )
        },
      },
      {
        id: 'collections',
        header: 'Collections',
        cell: ({ row }) => <CollectionsCell device={row.original} />,
        enableSorting: false,
      },
      {
        accessorKey: 'created_at',
        header: 'Submitted',
        cell: ({ row }) =>
          format(new Date(row.original.created_at), 'dd MMM yyyy'),
      },
      {
        id: 'actions',
        header: '',
        cell: ({ row }) => (
          <RowActions
            device={row.original}
            availableCollections={availableCollections}
          />
        ),
        enableSorting: false,
      },
    ],
    [availableCollections],
  )

  const table = useReactTable({
    data: initialData,
    columns,
    state: { sorting, columnFilters, rowSelection, globalFilter },
    enableRowSelection: true,
    onSortingChange: setSorting,
    onColumnFiltersChange: setColumnFilters,
    onRowSelectionChange: setRowSelection,
    onGlobalFilterChange: setGlobalFilter,
    globalFilterFn: (row, _id, filterValue: string) => {
      const q = filterValue.toLowerCase()
      if (!q) return true
      const d = row.original
      const brandName = d.brand
        ? pickName(d.brand.brand_translations, d.brand.slug).toLowerCase()
        : ''
      return (
        d.title.toLowerCase().includes(q) ||
        brandName.includes(q) ||
        (d.seller?.name?.toLowerCase().includes(q) ?? false)
      )
    },
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
    getFilteredRowModel: getFilteredRowModel(),
    getPaginationRowModel: getPaginationRowModel(),
    initialState: { pagination: { pageSize: 20 } },
  })

  const statusFilter =
    (table.getColumn('status')?.getFilterValue() as string | undefined) ??
    'all'

  const selectedRows = table.getSelectedRowModel().rows
  const selectedIds = selectedRows.map((r) => r.original.id)
  const selectedCount = selectedIds.length

  const runBulk = (action: BulkAction) => {
    startTransition(async () => {
      try {
        await Promise.all(
          selectedIds.map((id) => {
            if (action === 'approve') return approveDevice(id)
            if (action === 'reject') return rejectDevice(id)
            return deleteDevice(id)
          }),
        )
        toast.success(
          `${BULK_LABEL[action]} applied to ${selectedCount} device${
            selectedCount === 1 ? '' : 's'
          }.`,
        )
        table.resetRowSelection()
      } catch (err) {
        toast.error(
          err instanceof Error ? err.message : 'Bulk action failed.',
        )
      } finally {
        setPendingBulk(null)
      }
    })
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-1 flex-col gap-2 sm:flex-row sm:items-center">
          <Input
            placeholder="Search title, brand, seller…"
            value={globalFilter}
            onChange={(e) => setGlobalFilter(e.target.value)}
            className="sm:max-w-xs"
          />
          <Select
            value={statusFilter}
            onValueChange={(v) =>
              table
                .getColumn('status')
                ?.setFilterValue(v === 'all' ? undefined : v)
            }
          >
            <SelectTrigger className="sm:w-44">
              <SelectValue placeholder="Status" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">All statuses</SelectItem>
              {DEVICE_STATUSES.map((s) => (
                <SelectItem key={s} value={s} className="capitalize">
                  {s}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {selectedCount > 0 ? (
            <>
              <span className="text-sm text-muted-foreground">
                {selectedCount} selected
              </span>
              <BulkActionButton
                label="Approve"
                icon={Check}
                onClick={() => setPendingBulk('approve')}
                disabled={isPending}
              />
              <BulkActionButton
                label="Reject"
                icon={X}
                onClick={() => setPendingBulk('reject')}
                disabled={isPending}
              />
              <BulkActionButton
                label="Delete"
                icon={Trash2}
                variant="destructive"
                onClick={() => setPendingBulk('delete')}
                disabled={isPending}
              />
            </>
          ) : null}
          <Button
            size="sm"
            variant="outline"
            onClick={handleRefresh}
            disabled={isRefreshing}
            className="gap-1.5"
          >
            <RefreshCw
              className={cn('size-4', isRefreshing && 'animate-spin')}
            />
            {isRefreshing ? 'Refreshing…' : 'Refresh'}
          </Button>
        </div>
      </div>

      <div className="rounded-md border">
        <Table>
          <TableHeader>
            {table.getHeaderGroups().map((group) => (
              <TableRow key={group.id}>
                {group.headers.map((header) => (
                  <TableHead key={header.id}>
                    {header.isPlaceholder
                      ? null
                      : flexRender(
                          header.column.columnDef.header,
                          header.getContext(),
                        )}
                  </TableHead>
                ))}
              </TableRow>
            ))}
          </TableHeader>
          <TableBody>
            {table.getRowModel().rows.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={columns.length}
                  className="h-24 text-center text-muted-foreground"
                >
                  No devices match the current filters.
                </TableCell>
              </TableRow>
            ) : (
              table.getRowModel().rows.map((row) => (
                <TableRow
                  key={row.id}
                  data-state={row.getIsSelected() ? 'selected' : undefined}
                >
                  {row.getVisibleCells().map((cell) => (
                    <TableCell key={cell.id}>
                      {flexRender(
                        cell.column.columnDef.cell,
                        cell.getContext(),
                      )}
                    </TableCell>
                  ))}
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <div className="flex items-center justify-between">
        <p className="text-sm text-muted-foreground">
          Page {table.getState().pagination.pageIndex + 1} of{' '}
          {table.getPageCount() || 1} · {table.getFilteredRowModel().rows.length}{' '}
          device{table.getFilteredRowModel().rows.length === 1 ? '' : 's'}
        </p>
        <div className="flex gap-2">
          <Button
            variant="outline"
            size="sm"
            onClick={() => table.previousPage()}
            disabled={!table.getCanPreviousPage()}
          >
            Previous
          </Button>
          <Button
            variant="outline"
            size="sm"
            onClick={() => table.nextPage()}
            disabled={!table.getCanNextPage()}
          >
            Next
          </Button>
        </div>
      </div>

      <AlertDialog
        open={pendingBulk !== null}
        onOpenChange={(open) => {
          if (!open) setPendingBulk(null)
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              {pendingBulk ? BULK_LABEL[pendingBulk] : ''} {selectedCount}{' '}
              device{selectedCount === 1 ? '' : 's'}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              {pendingBulk === 'delete'
                ? 'This permanently removes the selected devices. This cannot be undone.'
                : `This will mark the selected devices as ${
                    pendingBulk === 'approve' ? 'active' : 'rejected'
                  }.`}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              onClick={(e) => {
                e.preventDefault()
                if (pendingBulk) runBulk(pendingBulk)
              }}
              disabled={isPending}
              className={
                pendingBulk === 'delete'
                  ? 'bg-destructive text-white hover:bg-destructive/90'
                  : undefined
              }
            >
              {isPending ? 'Working…' : 'Confirm'}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  )
}

function CollectionsCell({ device }: { device: DeviceListItem }) {
  const memberships = (device.collection_devices ?? []).flatMap((m) =>
    m.collection
      ? [
          {
            id: m.collection.id,
            slug: m.collection.slug,
            name: pickName(
              m.collection.collection_translations,
              m.collection.slug,
            ),
          },
        ]
      : [],
  )

  if (memberships.length === 0) {
    return <span className="text-muted-foreground">—</span>
  }

  return (
    <div className="flex flex-wrap gap-1">
      {memberships.map((c) => (
        <Link key={c.id} href={Routes.collection(c.id)}>
          <Badge variant="secondary" className="hover:bg-muted">
            {c.name}
          </Badge>
        </Link>
      ))}
    </div>
  )
}

function BulkActionButton({
  label,
  icon: Icon,
  onClick,
  disabled,
  variant = 'outline',
}: {
  label: string
  icon: LucideIcon
  onClick: () => void
  disabled?: boolean
  variant?: 'outline' | 'destructive'
}) {
  return (
    <Button
      size="sm"
      variant={variant}
      onClick={onClick}
      disabled={disabled}
      className="gap-1.5"
    >
      <Icon className="size-4" />
      {label}
    </Button>
  )
}

function RowActions({
  device,
  availableCollections,
}: {
  device: DeviceListItem
  availableCollections: CollectionOption[]
}) {
  const [isPending, startTransition] = useTransition()
  const [confirmDelete, setConfirmDelete] = useState(false)
  const [collectionPickerOpen, setCollectionPickerOpen] = useState(false)

  const run = (fn: () => Promise<void>, successMsg: string) => {
    startTransition(async () => {
      try {
        await fn()
        toast.success(successMsg)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Action failed.')
      }
    })
  }

  return (
    <>
      <DropdownMenu>
        <DropdownMenuTrigger asChild>
          <Button variant="ghost" size="icon" disabled={isPending}>
            <MoreHorizontal className="size-4" />
            <span className="sr-only">Open actions</span>
          </Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end">
          <DropdownMenuLabel>Device actions</DropdownMenuLabel>
          <DropdownMenuItem asChild>
            <Link href={Routes.device(device.id)}>View details</Link>
          </DropdownMenuItem>
          <DropdownMenuSeparator />
          {device.status !== 'active' ? (
            <DropdownMenuItem
              onSelect={(e) => {
                e.preventDefault()
                run(
                  () => approveDevice(device.id),
                  'Device approved.',
                )
              }}
            >
              Approve
            </DropdownMenuItem>
          ) : null}
          {device.status !== 'rejected' ? (
            <DropdownMenuItem
              onSelect={(e) => {
                e.preventDefault()
                run(
                  () => rejectDevice(device.id),
                  'Device rejected.',
                )
              }}
            >
              Reject
            </DropdownMenuItem>
          ) : null}
          <DropdownMenuSeparator />
          <DropdownMenuItem
            onSelect={(e) => {
              e.preventDefault()
              setCollectionPickerOpen(true)
            }}
          >
            <Layers className="size-4" />
            Add to collection
          </DropdownMenuItem>
          <DropdownMenuSeparator />
          <DropdownMenuItem
            variant="destructive"
            onSelect={(e) => {
              e.preventDefault()
              setConfirmDelete(true)
            }}
          >
            Delete
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

      <AddToCollectionDialog
        open={collectionPickerOpen}
        onOpenChange={setCollectionPickerOpen}
        device={device}
        availableCollections={availableCollections}
      />

      <AlertDialog open={confirmDelete} onOpenChange={setConfirmDelete}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete device?</AlertDialogTitle>
            <AlertDialogDescription>
              &ldquo;{device.title}&rdquo; will be permanently removed. This
              cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-white hover:bg-destructive/90"
              disabled={isPending}
              onClick={(e) => {
                e.preventDefault()
                run(() => deleteDevice(device.id), 'Device deleted.')
                setConfirmDelete(false)
              }}
            >
              Delete
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  )
}

function AddToCollectionDialog({
  open,
  onOpenChange,
  device,
  availableCollections,
}: {
  open: boolean
  onOpenChange: (open: boolean) => void
  device: DeviceListItem
  availableCollections: CollectionOption[]
}) {
  const router = useRouter()
  const memberIds = useMemo(
    () =>
      new Set(
        (device.collection_devices ?? [])
          .map((m) => m.collection?.id)
          .filter((id): id is string => typeof id === 'string'),
      ),
    [device.collection_devices],
  )

  const candidates = useMemo(
    () => availableCollections.filter((c) => !memberIds.has(c.id)),
    [availableCollections, memberIds],
  )

  const [selected, setSelected] = useState<Set<string>>(new Set())
  const [pending, startTransition] = useTransition()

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
        await Promise.all(
          ids.map((collectionId) =>
            addDevicesToCollection(collectionId, [device.id]),
          ),
        )
        toast.success(
          `Added to ${ids.length} collection${ids.length === 1 ? '' : 's'}.`,
        )
        setSelected(new Set())
        onOpenChange(false)
        router.refresh()
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Failed to add.')
      }
    })
  }

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!pending) {
          onOpenChange(next)
          if (!next) setSelected(new Set())
        }
      }}
    >
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Add to collection</DialogTitle>
          <DialogDescription>
            Pick one or more collections for &ldquo;{device.title}&rdquo;.
            Already-attached collections are hidden.
          </DialogDescription>
        </DialogHeader>

        <div className="max-h-[320px] space-y-1 overflow-auto rounded-md border p-2">
          {availableCollections.length === 0 ? (
            <p className="px-2 py-3 text-sm text-muted-foreground">
              No collections exist yet.{' '}
              <Link
                href={Routes.collections}
                className="underline"
                onClick={() => onOpenChange(false)}
              >
                Create one first
              </Link>
              .
            </p>
          ) : candidates.length === 0 ? (
            <p className="px-2 py-3 text-sm text-muted-foreground">
              This device is already in every collection.
            </p>
          ) : (
            candidates.map((c) => (
              <label
                key={c.id}
                className="flex cursor-pointer items-center gap-2 rounded-sm px-2 py-1.5 hover:bg-muted"
              >
                <Checkbox
                  checked={selected.has(c.id)}
                  onCheckedChange={() => toggle(c.id)}
                />
                <div className="flex flex-1 items-baseline justify-between">
                  <span className="text-sm font-medium">{c.name}</span>
                  <span className="font-mono text-xs text-muted-foreground">
                    {c.slug}
                  </span>
                </div>
              </label>
            ))
          )}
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
            >
              {pending ? 'Adding…' : 'Add'}
            </Button>
          </div>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
