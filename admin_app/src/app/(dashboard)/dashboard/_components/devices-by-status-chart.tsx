'use client'

import { Bar, BarChart, CartesianGrid, XAxis, YAxis } from 'recharts'
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
  type ChartConfig,
} from '@/components/ui/chart'

export type DeviceStatusDatum = {
  status: 'pending' | 'active' | 'sold' | 'rejected'
  label: string
  count: number
}

const chartConfig: ChartConfig = {
  count: { label: 'Devices' },
  pending: { label: 'Pending', color: 'var(--chart-1)' },
  active: { label: 'Active', color: 'var(--chart-2)' },
  sold: { label: 'Sold', color: 'var(--chart-3)' },
  rejected: { label: 'Rejected', color: 'var(--chart-4)' },
}

export function DevicesByStatusChart({ data }: { data: DeviceStatusDatum[] }) {
  const shaped = data.map((d) => ({
    ...d,
    fill: `var(--color-${d.status})`,
  }))

  return (
    <ChartContainer config={chartConfig} className="h-64 w-full">
      <BarChart data={shaped} margin={{ top: 8, right: 8, left: 0, bottom: 0 }}>
        <CartesianGrid vertical={false} strokeDasharray="3 3" />
        <XAxis
          dataKey="label"
          tickLine={false}
          axisLine={false}
          tickMargin={8}
        />
        <YAxis
          allowDecimals={false}
          tickLine={false}
          axisLine={false}
          width={32}
        />
        <ChartTooltip cursor={false} content={<ChartTooltipContent />} />
        <Bar dataKey="count" radius={4} />
      </BarChart>
    </ChartContainer>
  )
}
