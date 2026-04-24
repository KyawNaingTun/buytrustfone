'use client'

import { useMemo, useState, useTransition } from 'react'
import Link from 'next/link'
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
  type SortingState,
} from '@tanstack/react-table'
import { format } from 'date-fns'
import { RefreshCw } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'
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
import { Routes } from '@/lib/constants/routes'
import {
  SAFE_TRADING_STATUSES,
  type SafeTradingListItem,
} from '@/types/safe-trading.types'
import {
  SAFE_TRADING_STATUS_LABELS,
  SafeTradingStatusBadge,
} from './safe-trading-status-badge'

export function SafeTradingTable({
  initialData,
}: {
  initialData: SafeTradingListItem[]
}) {
  const router = useRouter()
  const [sorting, setSorting] = useState<SortingState>([
    { id: 'created_at', desc: true },
  ])
  const [columnFilters, setColumnFilters] = useState<ColumnFiltersState>([])
  const [globalFilter, setGlobalFilter] = useState('')
  const [isRefreshing, startRefresh] = useTransition()

  const handleRefresh = () => {
    startRefresh(() => router.refresh())
  }

  const columns = useMemo<ColumnDef<SafeTradingListItem>[]>(
    () => [
      {
        accessorKey: 'id',
        header: 'Request',
        cell: ({ row }) => (
          <Link
            href={Routes.safeTradingRequest(row.original.id)}
            className="font-mono text-xs hover:underline"
          >
            {row.original.id.slice(0, 8)}
          </Link>
        ),
      },
      {
        id: 'buyer',
        header: 'Buyer',
        accessorFn: (row) => row.buyer?.name ?? '—',
      },
      {
        id: 'seller',
        header: 'Seller',
        accessorFn: (row) => row.seller?.name ?? '—',
      },
      {
        id: 'admin',
        header: 'Admin',
        accessorFn: (row) => row.admin?.name ?? '—',
        cell: ({ row }) => (
          <span
            className={cn(
              !row.original.admin && 'text-muted-foreground',
            )}
          >
            {row.original.admin?.name ?? 'Unassigned'}
          </span>
        ),
      },
      {
        accessorKey: 'status',
        header: 'Status',
        cell: ({ row }) => (
          <SafeTradingStatusBadge status={row.original.status} />
        ),
        filterFn: (row, id, value) => {
          if (!value || value === 'all') return true
          return row.getValue(id) === value
        },
      },
      {
        accessorKey: 'created_at',
        header: 'Requested',
        cell: ({ row }) =>
          row.original.created_at
            ? format(new Date(row.original.created_at), 'dd MMM yyyy, HH:mm')
            : '—',
      },
    ],
    [],
  )

  const table = useReactTable({
    data: initialData,
    columns,
    state: { sorting, columnFilters, globalFilter },
    onSortingChange: setSorting,
    onColumnFiltersChange: setColumnFilters,
    onGlobalFilterChange: setGlobalFilter,
    globalFilterFn: (row, _id, filterValue: string) => {
      const q = filterValue.toLowerCase()
      if (!q) return true
      const d = row.original
      return (
        d.id.toLowerCase().includes(q) ||
        (d.buyer?.name?.toLowerCase().includes(q) ?? false) ||
        (d.seller?.name?.toLowerCase().includes(q) ?? false) ||
        (d.admin?.name?.toLowerCase().includes(q) ?? false)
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

  return (
    <div className="space-y-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-1 flex-col gap-2 sm:flex-row sm:items-center">
          <Input
            placeholder="Search request id, buyer, seller, admin…"
            value={globalFilter}
            onChange={(e) => setGlobalFilter(e.target.value)}
            className="sm:max-w-sm"
          />
          <Select
            value={statusFilter}
            onValueChange={(v) =>
              table
                .getColumn('status')
                ?.setFilterValue(v === 'all' ? undefined : v)
            }
          >
            <SelectTrigger className="sm:w-52">
              <SelectValue placeholder="Status" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="all">All statuses</SelectItem>
              {SAFE_TRADING_STATUSES.map((s) => (
                <SelectItem key={s} value={s}>
                  {SAFE_TRADING_STATUS_LABELS[s]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>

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
                  No safe trading requests match the current filters.
                </TableCell>
              </TableRow>
            ) : (
              table.getRowModel().rows.map((row) => (
                <TableRow
                  key={row.id}
                  className="cursor-pointer"
                  onClick={() =>
                    router.push(Routes.safeTradingRequest(row.original.id))
                  }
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
          {table.getPageCount() || 1} ·{' '}
          {table.getFilteredRowModel().rows.length} request
          {table.getFilteredRowModel().rows.length === 1 ? '' : 's'}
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
    </div>
  )
}
