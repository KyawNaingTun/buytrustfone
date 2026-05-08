import Link from 'next/link'
import { ArrowLeft, Info } from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Alert,
  AlertDescription,
  AlertTitle,
} from '@/components/ui/alert'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import type { CreditEarningRule } from '@/types/credits.types'
import { EarningRulesTable } from './_components/earning-rules-table'

export default async function CreditEarningRulesPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.creditEarningRules)
    .select('*')
    .order('sort_order', { ascending: true })
    .returns<CreditEarningRule[]>()

  if (error) {
    throw new Error(`Failed to load earning rules: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <Button asChild variant="ghost" size="sm" className="-ml-2 gap-1.5">
          <Link href={Routes.credits}>
            <ArrowLeft className="size-4" /> Back to Credits
          </Link>
        </Button>
        <h1 className="text-2xl font-semibold tracking-tight">
          Earning Rules
        </h1>
        <p className="text-sm text-muted-foreground">
          Free credits users can earn via in-app actions. Awards happen
          automatically via DB triggers — toggle "Active" off to stop new
          awards without touching past payouts.
        </p>
      </div>

      <Alert>
        <Info className="size-4" />
        <AlertTitle>How awards work</AlertTitle>
        <AlertDescription>
          Each rule fires at most once per user (idempotent via the
          <code className="mx-1 rounded bg-muted px-1 text-xs">
            user_credit_earnings
          </code>
          ledger). Editing the amount only affects future awards — past
          payouts in the credit transactions ledger are not retroactively
          repriced.
        </AlertDescription>
      </Alert>

      <EarningRulesTable rules={data ?? []} />
    </div>
  )
}
