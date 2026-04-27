import { z } from 'zod'

export const newsActionTypeEnum = z.enum([
  'none',
  'external_url',
  'deep_link',
])
export type NewsActionType = z.infer<typeof newsActionTypeEnum>

export const newsTargetEnum = z.enum(['all', 'buyers', 'sellers'])
export type NewsTarget = z.infer<typeof newsTargetEnum>

export const newsNotificationSchema = z
  .object({
    title: z.string().trim().min(1, 'Title is required.').max(100),
    body: z.string().trim().min(1, 'Body is required.').max(500),
    action_type: newsActionTypeEnum,
    action_url: z.string().trim().max(2048).optional().or(z.literal('')),
    target: newsTargetEnum,
  })
  .refine(
    (v) =>
      v.action_type === 'none' ||
      (v.action_url !== undefined && v.action_url.length > 0),
    {
      path: ['action_url'],
      message: 'Action URL is required when action type is not "None".',
    },
  )

export type NewsNotificationFormValues = z.infer<typeof newsNotificationSchema>
