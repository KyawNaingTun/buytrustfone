import { elasticsearch } from '../../config/elasticsearch'
import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { logger } from '../../shared/utils/logger'

export interface SupabaseWebhookEvent {
  type: 'INSERT' | 'UPDATE' | 'DELETE'
  table: string
  record: Record<string, unknown>
  old_record?: Record<string, unknown>
}

export class SyncService {
  async syncDevice(event: SupabaseWebhookEvent) {
    const { type, record, old_record } = event

    if (type === 'DELETE') {
      const id = (old_record?.id ?? record?.id) as string | undefined
      if (!id) return
      try {
        await elasticsearch.delete({ index: 'devices', id })
      } catch (err) {
        logger.warn({ err, id }, 'failed to delete device from elasticsearch')
      }
      return
    }

    const id = record?.id as string | undefined
    if (!id) return

    const supabase = createSupabaseAdminClient()
    const { data: device, error } = await supabase
      .from(Tables.devices)
      .select('*, brands(*), categories(*), conditions(*)')
      .eq('id', id)
      .single()

    if (error || !device) {
      logger.warn({ err: error, id }, 'device not found for sync')
      return
    }

    const brand = (device.brands as { name?: string } | null)?.name ?? null
    const condition = (device.conditions as { name?: string } | null)?.name ?? null

    await elasticsearch.index({
      index: 'devices',
      id: device.id,
      document: {
        id: device.id,
        title: device.title,
        description: device.description,
        brand,
        model: device.model,
        year: device.year,
        price: device.price,
        status: device.status,
        condition,
        specifications: device.specifications,
        features: device.features,
        created_at: device.created_at,
      },
    })
  }
}

export const syncService = new SyncService()
