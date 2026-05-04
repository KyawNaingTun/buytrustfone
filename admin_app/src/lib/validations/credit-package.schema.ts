import { z } from 'zod'

export const creditPackageSchema = z.object({
  name: z.string().min(1, 'Name is required').max(100),
  name_my: z.string().min(1, 'Burmese name is required').max(100),
  credits: z.number().int().min(1, 'Credits must be at least 1'),
  bonus: z.number().int().min(0, 'Bonus cannot be negative'),
  price_mmk: z.number().int().min(1, 'Price must be at least 1'),
  is_active: z.boolean(),
  sort_order: z.number().int().min(0),
})

export type CreditPackageFormValues = z.infer<typeof creditPackageSchema>
