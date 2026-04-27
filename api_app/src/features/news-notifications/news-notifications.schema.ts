import { z } from 'zod'

export const newsActionTypeEnum = z.enum(['none', 'external_url', 'deep_link'])
export const newsTargetEnum = z.enum(['all', 'buyers', 'sellers'])

export const createNewsNotificationSchema = z
  .object({
    title: z.string().trim().min(1).max(100),
    body: z.string().trim().min(1).max(500),
    actionType: newsActionTypeEnum.default('none'),
    actionUrl: z.string().trim().min(1).max(2048).optional(),
    target: newsTargetEnum.default('all'),
  })
  .refine(
    (data) =>
      data.actionType === 'none' ||
      (data.actionUrl !== undefined && data.actionUrl.length > 0),
    {
      message: 'actionUrl is required when actionType is not "none"',
      path: ['actionUrl'],
    },
  )

export type CreateNewsNotificationDto = z.infer<
  typeof createNewsNotificationSchema
>

export const updateNewsNotificationSchema = createNewsNotificationSchema

export type UpdateNewsNotificationDto = z.infer<
  typeof updateNewsNotificationSchema
>
