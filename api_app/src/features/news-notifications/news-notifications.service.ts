import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import { ConflictError, NotFoundError } from '../../shared/errors/http-errors'
import { notificationsService } from '../notifications/notifications.service'
import type {
  CreateNewsNotificationDto,
  UpdateNewsNotificationDto,
} from './news-notifications.schema'

export class NewsNotificationsService {
  async list() {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.newsNotifications)
      .select('*')
      .order('created_at', { ascending: false })

    if (error) throw new AppError(error.message)
    return data ?? []
  }

  async getById(id: string) {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.newsNotifications)
      .select('*')
      .eq('id', id)
      .single()

    if (error || !data) throw new NotFoundError('News notification not found')
    return data
  }

  async create(dto: CreateNewsNotificationDto, createdBy: string) {
    const supabase = createSupabaseAdminClient()
    const { data, error } = await supabase
      .from(Tables.newsNotifications)
      .insert({
        title: dto.title,
        body: dto.body,
        action_type: dto.actionType,
        action_url: dto.actionUrl ?? null,
        target: dto.target,
        status: 'draft',
        created_by: createdBy,
      })
      .select()
      .single()

    if (error || !data) throw new AppError(error?.message ?? 'Create failed')
    return data
  }

  async update(id: string, dto: UpdateNewsNotificationDto) {
    const supabase = createSupabaseAdminClient()
    const existing = await this.getById(id)
    if (existing.status === 'sent') {
      throw new ConflictError('Cannot edit a sent news notification')
    }

    const { data, error } = await supabase
      .from(Tables.newsNotifications)
      .update({
        title: dto.title,
        body: dto.body,
        action_type: dto.actionType,
        action_url: dto.actionUrl ?? null,
        target: dto.target,
      })
      .eq('id', id)
      .select()
      .single()

    if (error || !data) throw new AppError(error?.message ?? 'Update failed')
    return data
  }

  async remove(id: string) {
    const supabase = createSupabaseAdminClient()
    const existing = await this.getById(id)
    if (existing.status === 'sent') {
      throw new ConflictError('Cannot delete a sent news notification')
    }

    const { error } = await supabase
      .from(Tables.newsNotifications)
      .delete()
      .eq('id', id)

    if (error) throw new AppError(error.message)
    return { success: true }
  }

  async send(id: string) {
    const supabase = createSupabaseAdminClient()
    const news = await this.getById(id)
    if (news.status === 'sent') {
      throw new ConflictError('Already sent')
    }

    const userIds = await this.resolveTargetUserIds(news.target)

    if (userIds.length > 0) {
      await notificationsService.sendNews({
        userIds,
        newsId: news.id,
        title: news.title,
        body: news.body,
        actionType: news.action_type as 'none' | 'external_url' | 'deep_link',
        actionUrl: news.action_url,
      })
    }

    const { error } = await supabase
      .from(Tables.newsNotifications)
      .update({ status: 'sent', sent_at: new Date().toISOString() })
      .eq('id', id)

    if (error) throw new AppError(error.message)

    return { success: true, recipients: userIds.length }
  }

  private async resolveTargetUserIds(target: string): Promise<string[]> {
    const supabase = createSupabaseAdminClient()
    // Targeting refinement (buyers/sellers segments) lands when role tagging is
    // ready. For now, all targets resolve to every user.
    void target
    const { data } = await supabase.from(Tables.users).select('id')
    return (data ?? []).map((u: { id: string }) => u.id)
  }
}

export const newsNotificationsService = new NewsNotificationsService()
