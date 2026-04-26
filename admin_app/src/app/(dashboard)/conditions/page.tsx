import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import {
  ConditionsManager,
  type Condition,
} from './_components/conditions-manager'

export default async function ConditionsPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.conditions)
    .select(
      'id, slug, sort, condition_translations(lang_code, name, description)',
    )
    .order('sort', { ascending: true })
    .order('slug', { ascending: true })
    .returns<Condition[]>()

  if (error) {
    throw new Error(`Failed to load conditions: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Conditions</h1>
        <p className="text-sm text-muted-foreground">
          Manage the condition labels sellers can apply to their listings.
        </p>
      </div>

      <ConditionsManager initialData={data ?? []} />
    </div>
  )
}
