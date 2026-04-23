import { z } from 'zod'

export const searchDevicesQuerySchema = z.object({
  q: z.string().trim().min(1).optional(),
  brand: z.string().optional(),
  categoryId: z.string().optional(),
  conditionId: z.string().optional(),
  minPrice: z.coerce.number().nonnegative().optional(),
  maxPrice: z.coerce.number().nonnegative().optional(),
  ram: z.string().optional(),
  storage: z.string().optional(),
  processor: z.string().optional(),
  sort: z.enum(['price_asc', 'price_desc', 'newest', 'relevance']).default('relevance'),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(20),
})

export type SearchDevicesQuery = z.infer<typeof searchDevicesQuerySchema>
