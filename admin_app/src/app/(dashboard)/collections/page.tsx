import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import {
  CollectionsManager,
  type Collection,
} from './_components/collections-manager'

export default async function CollectionsPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.collections)
    .select(
      'id, slug, style, image_url, sort, created_at, ' +
        'collection_translations(lang_code, name, description), ' +
        'collection_devices(device_id)',
    )
    .order('sort', { ascending: true })
    .order('slug', { ascending: true })
    .returns<Collection[]>()

  if (error) {
    throw new Error(`Failed to load collections: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Collections</h1>
        <p className="text-sm text-muted-foreground">
          Curate sets of devices that appear together on the marketplace.
        </p>
      </div>

      <CollectionsManager initialData={data ?? []} />
    </div>
  )
}
