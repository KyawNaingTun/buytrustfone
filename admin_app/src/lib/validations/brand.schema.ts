import { z } from 'zod'

export const brandSchema = z.object({
  name: z.string().trim().min(1, 'Brand name is required.').max(100),
  logo_url: z
    .string()
    .trim()
    .url('Must be a valid URL.')
    .or(z.literal(''))
    .optional(),
})

export type BrandFormValues = z.infer<typeof brandSchema>
