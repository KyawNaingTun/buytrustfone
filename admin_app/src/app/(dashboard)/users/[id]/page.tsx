import Link from 'next/link'
import Image from 'next/image'
import { notFound } from 'next/navigation'
import { format } from 'date-fns'
import { ArrowLeft, BadgeCheck, MapPin, Phone, Star } from 'lucide-react'
import {
  Avatar,
  AvatarFallback,
  AvatarImage,
} from '@/components/ui/avatar'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import { pickName } from '@/lib/i18n/pick-translation'
import {
  DEVICE_STATUSES,
  type DeviceStatus,
} from '@/types/device.types'
import { DeviceStatusBadge } from '../../devices/_components/device-status-badge'
import { VerifyUserButton } from '../_components/verify-user-button'

type UserDetailRow = {
  id: string
  name: string | null
  avatar_url: string | null
  phone: string | null
  city: string | null
  state: string | null
  country: string | null
  is_verified: boolean
  verified_at: string | null
  created_at: string
  updated_at: string | null
}

type UserDeviceRow = {
  id: string
  title: string
  price: number
  status: DeviceStatus
  created_at: string
  brand: {
    slug: string
    brand_translations: { lang_code: string; name: string }[] | null
  } | null
  device_images: { url: string; is_primary: boolean }[] | null
}

type RatingRow = {
  id: string
  score: number
  comment: string | null
  created_at: string
  device_id: string | null
  rater: {
    id: string
    name: string | null
    avatar_url: string | null
  } | null
}

const USER_DEVICES_SELECT = `
  id,
  title,
  price,
  status,
  created_at,
  brand:brands(slug, brand_translations(lang_code, name)),
  device_images(url, is_primary)
`

const USER_RATINGS_SELECT = `
  id,
  score,
  comment,
  created_at,
  device_id,
  rater:users!ratings_rater_id_fkey(id, name, avatar_url)
`

function formatCurrency(value: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0,
  }).format(value)
}

function initials(name: string | null): string {
  if (!name) return '?'
  const parts = name.trim().split(/\s+/)
  const first = parts[0]?.[0] ?? ''
  const last = parts.length > 1 ? (parts[parts.length - 1][0] ?? '') : ''
  return (first + last).toUpperCase() || '?'
}

function locationString(u: UserDetailRow): string {
  return [u.city, u.state, u.country].filter(Boolean).join(', ') || '—'
}

function primaryImage(
  images: UserDeviceRow['device_images'],
): string | null {
  if (!images?.length) return null
  const primary = images.find((i) => i.is_primary)
  return primary?.url ?? images[0]?.url ?? null
}

export default async function UserDetailPage({
  params,
}: {
  params: Promise<{ id: string }>
}) {
  const { id } = await params
  const supabase = await createSupabaseServerClient()

  const [userRes, devicesRes, ratingsRes] = await Promise.all([
    supabase
      .from(Tables.users)
      .select(
        'id, name, avatar_url, phone, city, state, country, is_verified, verified_at, created_at, updated_at',
      )
      .eq('id', id)
      .maybeSingle<UserDetailRow>(),
    supabase
      .from(Tables.devices)
      .select(USER_DEVICES_SELECT)
      .eq('seller_id', id)
      .order('created_at', { ascending: false })
      .returns<UserDeviceRow[]>(),
    supabase
      .from(Tables.ratings)
      .select(USER_RATINGS_SELECT)
      .eq('ratee_id', id)
      .order('created_at', { ascending: false })
      .returns<RatingRow[]>(),
  ])

  if (userRes.error) {
    throw new Error(`Failed to load user: ${userRes.error.message}`)
  }
  if (!userRes.data) notFound()

  const user = userRes.data
  const devices = devicesRes.data ?? []
  const ratings = ratingsRes.data ?? []

  const deviceStatusCounts = DEVICE_STATUSES.reduce<Record<DeviceStatus, number>>(
    (acc, s) => {
      acc[s] = 0
      return acc
    },
    { pending: 0, active: 0, sold: 0, rejected: 0 },
  )
  for (const d of devices) {
    deviceStatusCounts[d.status] += 1
  }

  const ratingsAvg =
    ratings.length > 0
      ? ratings.reduce((sum, r) => sum + r.score, 0) / ratings.length
      : null

  return (
    <div className="space-y-6">
      <Button asChild variant="ghost" size="sm" className="-ml-3 gap-1">
        <Link href={Routes.users}>
          <ArrowLeft className="size-4" />
          Back to users
        </Link>
      </Button>

      <div className="flex flex-col gap-4 sm:flex-row sm:items-center">
        <Avatar className="size-16">
          {user.avatar_url ? (
            <AvatarImage src={user.avatar_url} alt="" />
          ) : null}
          <AvatarFallback className="text-lg">
            {initials(user.name)}
          </AvatarFallback>
        </Avatar>
        <div className="flex-1 space-y-1">
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-2xl font-semibold tracking-tight">
              {user.name ?? 'Unnamed user'}
            </h1>
            {user.is_verified ? (
              <Badge
                variant="outline"
                className="gap-1 border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400"
              >
                <BadgeCheck className="size-3" />
                Verified
                {user.verified_at ? (
                  <span className="text-xs opacity-70">
                    · {format(new Date(user.verified_at), 'dd MMM yyyy')}
                  </span>
                ) : null}
              </Badge>
            ) : null}
          </div>
          <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-muted-foreground">
            {user.phone ? (
              <span className="inline-flex items-center gap-1">
                <Phone className="size-3.5" />
                {user.phone}
              </span>
            ) : null}
            <span className="inline-flex items-center gap-1">
              <MapPin className="size-3.5" />
              {locationString(user)}
            </span>
          </div>
          <p className="text-xs text-muted-foreground">ID: {user.id}</p>
        </div>
        <VerifyUserButton userId={user.id} isVerified={user.is_verified} />
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard
          title="Account created"
          value={format(new Date(user.created_at), 'dd MMM yyyy')}
          description={
            user.updated_at
              ? `Updated ${format(new Date(user.updated_at), 'dd MMM yyyy')}`
              : 'Never updated'
          }
        />
        <StatCard
          title="Total listings"
          value={devices.length.toLocaleString()}
          description={`${deviceStatusCounts.active} active · ${deviceStatusCounts.pending} pending`}
        />
        <StatCard
          title="Sold / rejected"
          value={`${deviceStatusCounts.sold} / ${deviceStatusCounts.rejected}`}
          description="Lifetime"
        />
        <StatCard
          title="Ratings received"
          value={
            ratingsAvg !== null
              ? `${ratingsAvg.toFixed(1)} ★`
              : '—'
          }
          description={`${ratings.length} rating${
            ratings.length === 1 ? '' : 's'
          }`}
        />
      </div>

      <Card>
        <CardHeader className="flex-row items-center justify-between space-y-0">
          <div>
            <CardTitle>Listings</CardTitle>
            <CardDescription>
              Every device this user has submitted to the marketplace.
            </CardDescription>
          </div>
        </CardHeader>
        <CardContent>
          {devices.length === 0 ? (
            <p className="text-sm text-muted-foreground">No listings yet.</p>
          ) : (
            <div className="rounded-md border">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead className="w-16"></TableHead>
                    <TableHead>Title</TableHead>
                    <TableHead>Brand</TableHead>
                    <TableHead>Price</TableHead>
                    <TableHead>Status</TableHead>
                    <TableHead>Submitted</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {devices.map((device) => {
                    const url = primaryImage(device.device_images)
                    return (
                      <TableRow key={device.id}>
                        <TableCell>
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
                        </TableCell>
                        <TableCell>
                          <Link
                            href={Routes.device(device.id)}
                            className="font-medium hover:underline"
                          >
                            {device.title}
                          </Link>
                        </TableCell>
                        <TableCell className="text-muted-foreground">
                          {device.brand
                            ? pickName(
                                device.brand.brand_translations,
                                device.brand.slug,
                              )
                            : '—'}
                        </TableCell>
                        <TableCell>{formatCurrency(device.price)}</TableCell>
                        <TableCell>
                          <DeviceStatusBadge status={device.status} />
                        </TableCell>
                        <TableCell className="text-muted-foreground">
                          {format(new Date(device.created_at), 'dd MMM yyyy')}
                        </TableCell>
                      </TableRow>
                    )
                  })}
                </TableBody>
              </Table>
            </div>
          )}
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Ratings received</CardTitle>
          <CardDescription>
            Feedback from other marketplace users.
          </CardDescription>
        </CardHeader>
        <CardContent>
          {ratings.length === 0 ? (
            <p className="text-sm text-muted-foreground">
              No ratings received yet.
            </p>
          ) : (
            <ul className="space-y-4">
              {ratings.map((rating, i) => (
                <li key={rating.id}>
                  {i > 0 ? <Separator className="mb-4" /> : null}
                  <div className="flex items-start gap-3">
                    <Avatar className="size-9">
                      {rating.rater?.avatar_url ? (
                        <AvatarImage src={rating.rater.avatar_url} alt="" />
                      ) : null}
                      <AvatarFallback>
                        {initials(rating.rater?.name ?? null)}
                      </AvatarFallback>
                    </Avatar>
                    <div className="flex-1 space-y-1">
                      <div className="flex items-center gap-2">
                        {rating.rater?.id ? (
                          <Link
                            href={Routes.user(rating.rater.id)}
                            className="text-sm font-medium hover:underline"
                          >
                            {rating.rater.name ?? 'Unnamed user'}
                          </Link>
                        ) : (
                          <span className="text-sm font-medium">
                            Unknown rater
                          </span>
                        )}
                        <Badge
                          variant="outline"
                          className="gap-1 border-amber-500/30 bg-amber-500/10 text-amber-700 dark:text-amber-400"
                        >
                          <Star className="size-3 fill-current" />
                          {rating.score}
                        </Badge>
                        <span className="text-xs text-muted-foreground">
                          {format(new Date(rating.created_at), 'dd MMM yyyy')}
                        </span>
                      </div>
                      {rating.comment ? (
                        <p className="text-sm text-muted-foreground">
                          {rating.comment}
                        </p>
                      ) : null}
                      {rating.device_id ? (
                        <Link
                          href={Routes.device(rating.device_id)}
                          className="text-xs text-muted-foreground hover:underline"
                        >
                          View device →
                        </Link>
                      ) : null}
                    </div>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>
    </div>
  )
}

function StatCard({
  title,
  value,
  description,
}: {
  title: string
  value: string
  description: string
}) {
  return (
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-sm font-medium text-muted-foreground">
          {title}
        </CardTitle>
      </CardHeader>
      <CardContent>
        <div className="text-2xl font-semibold">{value}</div>
        <p className="text-xs text-muted-foreground">{description}</p>
      </CardContent>
    </Card>
  )
}
