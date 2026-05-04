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
import type { CreditSpendRate } from '@/types/credits.types'
import { RatesTable } from './_components/rates-table'

export default async function CreditRatesPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.creditSpendRates)
    .select('*')
    .order('key', { ascending: true })
    .returns<CreditSpendRate[]>()

  if (error) {
    throw new Error(`Failed to load spend rates: ${error.message}`)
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
          Spend Rates
        </h1>
        <p className="text-sm text-muted-foreground">
          Set how many credits each platform feature costs. Changes apply to
          new charges only — existing transactions are not retroactively
          repriced.
        </p>
      </div>

      <Alert>
        <Info className="size-4" />
        <AlertTitle>Cache window</AlertTitle>
        <AlertDescription>
          The API caches rates for ~60 seconds. Saving here also asks the API
          to drop the cache so changes take effect immediately.
        </AlertDescription>
      </Alert>

      <RatesTable rates={data ?? []} />
    </div>
  )
}
