import { z } from 'zod'

export const conditionSchema = z.object({
  name: z.string().trim().min(1, 'Condition name is required.').max(100),
})

export type ConditionFormValues = z.infer<typeof conditionSchema>
