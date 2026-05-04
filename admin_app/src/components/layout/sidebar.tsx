'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import {
  LayoutDashboard,
  Smartphone,
  Users,
  Tag,
  FolderTree,
  Gauge,
  Layers,
  Megaphone,
  ShieldCheck,
  Star,
  Coins,
  Settings,
  type LucideIcon,
} from 'lucide-react'
import {
  Sidebar as UiSidebar,
  SidebarContent,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
} from '@/components/ui/sidebar'
import { Routes } from '@/lib/constants/routes'

type NavItem = {
  label: string
  href: string
  icon: LucideIcon
}

const mainNav: NavItem[] = [
  { label: 'Dashboard', href: Routes.dashboard, icon: LayoutDashboard },
  { label: 'Devices', href: Routes.devices, icon: Smartphone },
  { label: 'Users', href: Routes.users, icon: Users },
  { label: 'Safe Trading', href: Routes.safeTrading, icon: ShieldCheck },
  { label: 'Credits', href: Routes.credits, icon: Coins },
  { label: 'Ratings', href: Routes.ratings, icon: Star },
  { label: 'News', href: Routes.newsNotifications, icon: Megaphone },
]

const catalogNav: NavItem[] = [
  { label: 'Brands', href: Routes.brands, icon: Tag },
  { label: 'Categories', href: Routes.categories, icon: FolderTree },
  { label: 'Conditions', href: Routes.conditions, icon: Gauge },
  { label: 'Collections', href: Routes.collections, icon: Layers },
]

const systemNav: NavItem[] = [
  { label: 'Settings', href: Routes.settings, icon: Settings },
]

function isActive(pathname: string, href: string): boolean {
  if (href === Routes.dashboard) return pathname === href
  return pathname === href || pathname.startsWith(`${href}/`)
}

function NavGroup({ label, items }: { label: string; items: NavItem[] }) {
  const pathname = usePathname()

  return (
    <SidebarGroup>
      <SidebarGroupLabel>{label}</SidebarGroupLabel>
      <SidebarGroupContent>
        <SidebarMenu>
          {items.map((item) => {
            const Icon = item.icon
            return (
              <SidebarMenuItem key={item.href}>
                <SidebarMenuButton
                  asChild
                  isActive={isActive(pathname, item.href)}
                  tooltip={item.label}
                >
                  <Link href={item.href}>
                    <Icon />
                    <span>{item.label}</span>
                  </Link>
                </SidebarMenuButton>
              </SidebarMenuItem>
            )
          })}
        </SidebarMenu>
      </SidebarGroupContent>
    </SidebarGroup>
  )
}

export function Sidebar() {
  return (
    <UiSidebar collapsible="icon">
      <SidebarHeader>
        <div className="flex items-center gap-2 px-2 py-1.5">
          <div className="flex size-8 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <ShieldCheck className="size-4" />
          </div>
          <div className="flex flex-col leading-tight group-data-[collapsible=icon]:hidden">
            <span className="text-sm font-semibold">Marketplace</span>
            <span className="text-xs text-muted-foreground">Admin</span>
          </div>
        </div>
      </SidebarHeader>

      <SidebarContent>
        <NavGroup label="Main" items={mainNav} />
        <NavGroup label="Catalog" items={catalogNav} />
        <NavGroup label="System" items={systemNav} />
      </SidebarContent>
    </UiSidebar>
  )
}
