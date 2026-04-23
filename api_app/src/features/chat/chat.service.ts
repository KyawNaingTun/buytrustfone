import { createSupabaseAdminClient } from '../../config/supabase'
import { Tables } from '../../shared/supabase/tables'
import { AppError } from '../../shared/errors/app-error'
import { ForbiddenError } from '../../shared/errors/http-errors'

export class ChatService {
  async sendMessage(params: {
    conversationId: string
    senderId: string
    content: string
  }) {
    const supabase = createSupabaseAdminClient()

    const { data: participant } = await supabase
      .from(Tables.conversationParticipants)
      .select('id')
      .eq('conversation_id', params.conversationId)
      .eq('user_id', params.senderId)
      .single()

    if (!participant) {
      throw new ForbiddenError('You are not a participant in this conversation')
    }

    const { data, error } = await supabase
      .from(Tables.messages)
      .insert({
        conversation_id: params.conversationId,
        sender_id: params.senderId,
        content: params.content,
      })
      .select()
      .single()

    if (error) throw new AppError(error.message)
    return data
  }
}

export const chatService = new ChatService()
