import { z } from 'zod'

export const searchDevicesQuerySchema = z.object({
  q: z.string().trim().max(200).optional(),
  brand_id: z.string().uuid().optional(),
  category_id: z.string().uuid().optional(),
  condition_id: z.string().uuid().optional(),
  status: z.enum(['active', 'sold', 'pending']).default('active'),
  min_price: z.coerce.number().nonnegative().optional(),
  max_price: z.coerce.number().nonnegative().optional(),
  ram: z.string().optional(),
  storage: z.string().optional(),
  processor: z.string().optional(),
  country_id: z.coerce.number().int().positive().optional(),
  state_id: z.coerce.number().int().positive().optional(),
  city_id: z.coerce.number().int().positive().optional(),
  sort: z
    .enum(['relevance', 'price_asc', 'price_desc', 'newest'])
    .default('relevance'),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(50).default(20),
})

export type SearchDevicesQuery = z.infer<typeof searchDevicesQuerySchema>
