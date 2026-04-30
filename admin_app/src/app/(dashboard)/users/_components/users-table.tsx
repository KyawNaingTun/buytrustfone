'use client'

import Link from 'next/link'
import { useMemo, useState } from 'react'
import { format } from 'date-fns'
import { BadgeCheck } from 'lucide-react'
import {
  Avatar,
  AvatarFallback,
  AvatarImage,
} from '@/components/ui/avatar'
import { Badge } from '@/components/ui/badge'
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

export type UserRow = {
  id: string
  name: string | null
  avatar_url: string | null
  phone: string | null
  city: string | null
  country: string | null
  is_verified: boolean
  created_at: string
}

function initials(name: string | null): string {
  if (!name) return '?'
  const parts = name.trim().split(/\s+/)
  const first = parts[0]?.[0] ?? ''
  const last = parts.length > 1 ? (parts[parts.length - 1][0] ?? '') : ''
  return (first + last).toUpperCase() || '?'
}

function location(user: UserRow): string {
  return [user.city, user.country].filter(Boolean).join(', ') || '—'
}

export function UsersTable({ initialData }: { initialData: UserRow[] }) {
  const [search, setSearch] = useState('')

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return initialData
    return initialData.filter((u) => {
      return (
        (u.name?.toLowerCase().includes(q) ?? false) ||
        (u.phone?.toLowerCase().includes(q) ?? false) ||
        (u.city?.toLowerCase().includes(q) ?? false) ||
        (u.country?.toLowerCase().includes(q) ?? false)
      )
    })
  }, [initialData, search])

  return (
    <div className="space-y-4">
      <Input
        placeholder="Search by name, phone, city, country…"
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        className="sm:max-w-md"
      />

      <div className="rounded-md border">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Name</TableHead>
              <TableHead>Phone</TableHead>
              <TableHead>Location</TableHead>
              <TableHead>Verified</TableHead>
              <TableHead>Joined</TableHead>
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
                    ? 'No users yet.'
                    : 'No users match your search.'}
                </TableCell>
              </TableRow>
            ) : (
              filtered.map((user) => (
                <TableRow key={user.id}>
                  <TableCell>
                    <Link
                      href={Routes.user(user.id)}
                      className="flex items-center gap-3 hover:underline"
                    >
                      <Avatar className="size-8">
                        {user.avatar_url ? (
                          <AvatarImage src={user.avatar_url} alt="" />
                        ) : null}
                        <AvatarFallback>{initials(user.name)}</AvatarFallback>
                      </Avatar>
                      <span className="font-medium">
                        {user.name ?? 'Unnamed user'}
                      </span>
                    </Link>
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {user.phone ?? '—'}
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {location(user)}
                  </TableCell>
                  <TableCell>
                    {user.is_verified ? (
                      <Badge
                        variant="outline"
                        className="gap-1 border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400"
                      >
                        <BadgeCheck className="size-3" />
                        Verified
                      </Badge>
                    ) : (
                      <span className="text-muted-foreground text-sm">—</span>
                    )}
                  </TableCell>
                  <TableCell className="text-muted-foreground">
                    {format(new Date(user.created_at), 'dd MMM yyyy')}
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <p className="text-sm text-muted-foreground">
        {filtered.length} of {initialData.length} user
        {initialData.length === 1 ? '' : 's'}
      </p>
    </div>
  )
}
