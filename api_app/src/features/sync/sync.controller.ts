import type { Request, Response } from 'express'
import { syncService, type SupabaseWebhookEvent } from './sync.service'
import { ValidationError } from '../../shared/errors/http-errors'

export class SyncController {
  syncDevice = async (req: Request, res: Response) => {
    const event = req.body as Partial<SupabaseWebhookEvent>
    if (!event?.type || !['INSERT', 'UPDATE', 'DELETE'].includes(event.type)) {
      throw new ValidationError('Invalid webhook payload: missing or unknown type')
    }
    if (!event.record && !event.old_record) {
      throw new ValidationError('Invalid webhook payload: missing record')
    }

    await syncService.syncDevice(event as SupabaseWebhookEvent)
    res.json({ data: { success: true } })
  }
}
