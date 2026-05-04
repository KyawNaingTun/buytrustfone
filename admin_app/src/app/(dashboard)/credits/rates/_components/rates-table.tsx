'use client'

import { useState, useTransition } from 'react'
import { format, formatDistanceToNow } from 'date-fns'
import { Save } from 'lucide-react'
import { toast } from 'sonner'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import type { CreditSpendRate } from '@/types/credits.types'
import { updateSpendRate } from '../actions'

export function RatesTable({ rates }: { rates: CreditSpendRate[] }) {
  return (
    <div className="rounded-md border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Feature</TableHead>
            <TableHead className="w-[200px] text-right">Cost (credits)</TableHead>
            <TableHead className="w-[200px]">Last updated</TableHead>
            <TableHead className="w-[140px] text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {rates.length === 0 ? (
            <TableRow>
              <TableCell
                colSpan={4}
                className="h-24 text-center text-muted-foreground"
              >
                No spend rates configured.
              </TableCell>
            </TableRow>
          ) : (
            rates.map((rate) => <RateRow key={rate.key} rate={rate} />)
          )}
        </TableBody>
      </Table>
    </div>
  )
}

function RateRow({ rate }: { rate: CreditSpendRate }) {
  const [amount, setAmount] = useState<string>(String(rate.amount))
  const [isPending, startTransition] = useTransition()

  const numeric = Number(amount)
  const isValid =
    Number.isFinite(numeric) && Number.isInteger(numeric) && numeric >= 0
  const isDirty = isValid && numeric !== rate.amount

  const handleSave = () => {
    if (!isDirty) return
    startTransition(async () => {
      try {
        await updateSpendRate(rate.key, numeric)
        toast.success(`Updated "${rate.label}" to ${numeric} credits.`)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Update failed.')
      }
    })
  }

  return (
    <TableRow>
      <TableCell>
        <div className="flex flex-col">
          <span className="font-medium">{rate.label}</span>
          {rate.description && (
            <span className="text-xs text-muted-foreground">
              {rate.description}
            </span>
          )}
          <span className="mt-0.5 font-mono text-[11px] text-muted-foreground">
            {rate.key}
          </span>
        </div>
      </TableCell>
      <TableCell className="text-right">
        <Input
          type="number"
          inputMode="numeric"
          min={0}
          step={1}
          value={amount}
          onChange={(e) => setAmount(e.target.value)}
          className="ml-auto w-32 text-right font-medium"
          disabled={isPending}
        />
        {!isValid && (
          <p className="mt-1 text-right text-xs text-destructive">
            Whole number ≥ 0
          </p>
        )}
      </TableCell>
      <TableCell>
        {rate.updated_at ? (
          <span
            className="text-sm text-muted-foreground"
            title={format(new Date(rate.updated_at), 'dd MMM yyyy, HH:mm')}
          >
            {formatDistanceToNow(new Date(rate.updated_at), {
              addSuffix: true,
            })}
          </span>
        ) : (
          <span className="text-xs text-muted-foreground">—</span>
        )}
      </TableCell>
      <TableCell className="text-right">
        <Button
          size="sm"
          onClick={handleSave}
          disabled={!isDirty || isPending}
          className="gap-1.5"
        >
          <Save className="size-4" />
          {isPending ? 'Saving…' : 'Save'}
        </Button>
      </TableCell>
    </TableRow>
  )
}
