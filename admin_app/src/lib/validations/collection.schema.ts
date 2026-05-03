import { z } from 'zod'

const slugRegex = /^[a-z0-9]+(?:-[a-z0-9]+)*$/

export const COLLECTION_STYLES = ['horizontal_listing', 'media_card'] as const
export type CollectionStyle = (typeof COLLECTION_STYLES)[number]

export const COLLECTION_STYLE_LABELS: Record<CollectionStyle, string> = {
  horizontal_listing: 'Horizontal listing',
  media_card: 'Media card',
}

export const collectionSchema = z.object({
  slug: z
    .string()
    .trim()
    .min(1, 'Slug is required.')
    .max(64)
    .regex(slugRegex, 'Slug must be lowercase, numbers, and hyphens only.'),
  style: z.enum(COLLECTION_STYLES),
  image_url: z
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
  description_en: z.string().trim().max(500).optional().or(z.literal('')),
  description_my: z.string().trim().max(500).optional().or(z.literal('')),
})

export type CollectionFormValues = z.infer<typeof collectionSchema>
