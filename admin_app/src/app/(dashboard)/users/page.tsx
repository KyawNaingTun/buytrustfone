import { createSupabaseServerClient } from '@/lib/supabase/server'
import { Tables } from '@/lib/constants/tables'
import { UsersTable, type UserRow } from './_components/users-table'

export default async function UsersPage() {
  const supabase = await createSupabaseServerClient()

  const { data, error } = await supabase
    .from(Tables.users)
    .select('id, name, avatar_url, phone, city, country, is_verified, created_at')
    .order('created_at', { ascending: false })
    .returns<UserRow[]>()

  if (error) {
    throw new Error(`Failed to load users: ${error.message}`)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">Users</h1>
        <p className="text-sm text-muted-foreground">
          Browse every registered marketplace user.
        </p>
      </div>

      <UsersTable initialData={data ?? []} />
    </div>
  )
}
