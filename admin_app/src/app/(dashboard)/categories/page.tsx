import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import {
  CategoriesManager,
  type Category,
} from './_components/categories-manager'

export default async function CategoriesPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.categories)
    .select('id, slug, sort, category_translations(lang_code, name)')
    .order('sort', { ascending: true })
    .order('slug', { ascending: true })
    .returns<Category[]>()

  if (error) {
    throw new Error(`Failed to load categories: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Categories</h1>
        <p className="text-sm text-muted-foreground">
          Manage the device categories that sellers can choose from.
        </p>
      </div>

      <CategoriesManager initialData={data ?? []} />
    </div>
  )
}
