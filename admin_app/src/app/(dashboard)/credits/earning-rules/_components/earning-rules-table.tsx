'use client'

import { useState, useTransition } from 'react'
import { format, formatDistanceToNow } from 'date-fns'
import { Save } from 'lucide-react'
import { toast } from 'sonner'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Switch } from '@/components/ui/switch'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'
import type { CreditEarningRule } from '@/types/credits.types'
import { updateEarningRule } from '../actions'

export function EarningRulesTable({ rules }: { rules: CreditEarningRule[] }) {
  return (
    <div className="rounded-md border">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Rule</TableHead>
            <TableHead className="w-[180px] text-right">Reward</TableHead>
            <TableHead className="w-[120px]">Active</TableHead>
            <TableHead className="w-[180px]">Last updated</TableHead>
            <TableHead className="w-[120px] text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {rules.length === 0 ? (
            <TableRow>
              <TableCell
                colSpan={5}
                className="h-24 text-center text-muted-foreground"
              >
                No earning rules configured.
              </TableCell>
            </TableRow>
          ) : (
            rules.map((rule) => <RuleRow key={rule.key} rule={rule} />)
          )}
        </TableBody>
      </Table>
    </div>
  )
}

function RuleRow({ rule }: { rule: CreditEarningRule }) {
  const [amount, setAmount] = useState<string>(String(rule.amount))
  const [isActive, setIsActive] = useState<boolean>(rule.is_active)
  const [isPending, startTransition] = useTransition()

  const numeric = Number(amount)
  const isValid =
    Number.isFinite(numeric) && Number.isInteger(numeric) && numeric >= 0
  const isDirty =
    isValid && (numeric !== rule.amount || isActive !== rule.is_active)

  const handleSave = () => {
    if (!isDirty) return
    startTransition(async () => {
      try {
        await updateEarningRule(rule.key, {
          amount: numeric,
          isActive,
        })
        toast.success(`Updated "${rule.label}".`)
      } catch (err) {
        toast.error(err instanceof Error ? err.message : 'Update failed.')
      }
    })
  }

  return (
    <TableRow>
      <TableCell>
        <div className="flex flex-col">
          <span className="font-medium">{rule.label}</span>
          {rule.description && (
            <span className="text-xs text-muted-foreground">
              {rule.description}
            </span>
          )}
          <span className="mt-0.5 font-mono text-[11px] text-muted-foreground">
            {rule.key}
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
        <div className="flex items-center gap-2">
          <Switch
            checked={isActive}
            onCheckedChange={setIsActive}
            disabled={isPending}
          />
          {!isActive && (
            <Badge variant="outline" className="text-muted-foreground">
              Disabled
            </Badge>
          )}
        </div>
      </TableCell>
      <TableCell>
        {rule.updated_at ? (
          <span
            className="text-sm text-muted-foreground"
            title={format(new Date(rule.updated_at), 'dd MMM yyyy, HH:mm')}
          >
            {formatDistanceToNow(new Date(rule.updated_at), {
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
