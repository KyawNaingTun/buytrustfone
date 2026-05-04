import Link from 'next/link'
import { ArrowLeft } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { Routes } from '@/lib/constants/routes'
import type { CreditPackage } from '@/types/credits.types'
import { PackageFormDialog } from './_components/package-form-dialog'
import { PackagesTable } from './_components/packages-table'

export default async function CreditPackagesPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.creditPackages)
    .select('*')
    .order('sort_order', { ascending: true })
    .returns<CreditPackage[]>()

  if (error) {
    throw new Error(`Failed to load credit packages: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <Button asChild variant="ghost" size="sm" className="-ml-2 gap-1.5">
            <Link href={Routes.credits}>
              <ArrowLeft className="size-4" /> Back to Credits
            </Link>
          </Button>
          <h1 className="text-2xl font-semibold tracking-tight">
            Credit Packages
          </h1>
          <p className="text-sm text-muted-foreground">
            Configure the packages users can buy. Inactive packages are hidden
            from buyers.
          </p>
        </div>
        <PackageFormDialog />
      </div>

      <PackagesTable packages={data ?? []} />
    </div>
  )
}
