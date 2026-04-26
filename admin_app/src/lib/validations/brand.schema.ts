import { z } from 'zod'

const slugRegex = /^[a-z0-9]+(?:-[a-z0-9]+)*$/

export const brandSchema = z.object({
  slug: z
    .string()
    .trim()
    .min(1, 'Slug is required.')
    .max(64)
    .regex(slugRegex, 'Slug must be lowercase, numbers, and hyphens only.'),
  logo_url: z
    .string()
    .trim()
    .url('Must be a valid URL.')
    .or(z.literal(''))
    .optional(),
  sort: z
    .number()
    .int('Sort must be a whole number.')
    .min(0, 'Sort must be 0 or greater.')
    .max(100000),
  name_en: z.string().trim().min(1, 'English name is required.').max(100),
  name_my: z.string().trim().max(100).optional().or(z.literal('')),
})

export type BrandFormValues = z.infer<typeof brandSchema>
