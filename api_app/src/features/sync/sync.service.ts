import { logger } from '../../shared/utils/logger'
import { searchService } from '../search/search.service'

export interface SupabaseWebhookEvent {
  type: 'INSERT' | 'UPDATE' | 'DELETE'
  table: string
  record: Record<string, unknown>
  old_record?: Record<string, unknown>
}

export class SyncService {
  // PostgreSQL FTS keeps the search index in-sync via the generated `search_vector`
  // column on the `devices` table — no external indexing step is needed.
  // This handler just invalidates Redis-cached search results so subsequent
  // queries see fresh data.
  async syncDevice(event: SupabaseWebhookEvent) {
    const id =
      (event.record?.id as string | undefined) ??
      (event.old_record?.id as string | undefined)

    try {
      await searchService.invalidateDeviceCache()
    } catch (err) {
      logger.warn(
        { err, id, type: event.type },
        'failed to invalidate search cache',
      )
    }
  }
}

export const syncService = new SyncService()
