import { LogOut } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Separator } from '@/components/ui/separator'
import { SidebarTrigger } from '@/components/ui/sidebar'
import { createSupabaseServerClient } from '@/lib/supabase/server'
import { signOutAction } from '@/app/(dashboard)/actions'

export async function Topbar() {
  const supabase = await createSupabaseServerClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  return (
    <header className="sticky top-0 z-10 flex h-14 items-center gap-2 border-b bg-background px-4">
      <SidebarTrigger className="-ml-1" />
      <Separator orientation="vertical" className="mr-2 h-4" />

      <div className="flex-1" />

      {user?.email ? (
        <span className="hidden text-sm text-muted-foreground sm:inline">
          {user.email}
        </span>
      ) : null}

      <form action={signOutAction}>
        <Button
          type="submit"
          variant="ghost"
          size="sm"
          className="gap-2"
        >
          <LogOut className="size-4" />
          <span className="hidden sm:inline">Sign out</span>
        </Button>
      </form>
    </header>
  )
}
