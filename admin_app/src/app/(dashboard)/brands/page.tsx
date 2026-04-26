import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { BrandsManager, type Brand } from './_components/brands-manager'

export default async function BrandsPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.brands)
    .select(
      'id, slug, logo_url, sort, created_at, brand_translations(lang_code, name)',
    )
    .order('sort', { ascending: true })
    .order('slug', { ascending: true })
    .returns<Brand[]>()

  if (error) {
    throw new Error(`Failed to load brands: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Brands</h1>
        <p className="text-sm text-muted-foreground">
          Manage the list of brands that sellers can attach to their listings.
        </p>
      </div>

      <BrandsManager initialData={data ?? []} />
    </div>
  )
}
