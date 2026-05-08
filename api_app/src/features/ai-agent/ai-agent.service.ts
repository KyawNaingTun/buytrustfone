import { generateText, type ModelMessage } from 'ai'
import { openai } from '../../config/openai'
import { AppError } from '../../shared/errors/app-error'

const SYSTEM_PROMPT = `You are a helpful assistant guiding a seller to list their second-hand mobile device on a marketplace.
Ask for: device name, brand, model, year, condition, price, RAM, storage, battery, camera, display, processor, warranty, location (country, state/region, city/township), and up to 3 photos.
Location is required. The marketplace currently operates in Myanmar — if the seller's locale or messages indicate Myanmar, you may default the country to Myanmar and only ask for state and city.
When you have collected all required information, respond with a JSON block wrapped in <listing_data>...</listing_data> tags. Include the keys "country", "state", and "city" with the human-readable names; the client will resolve them to IDs.
Be conversational and friendly. Ask one or two questions at a time — do not overwhelm the seller.
Respond in the same language the user writes in.`

export interface AiAgentMessage {
  role: 'user' | 'assistant'
  content: string
}

export interface AiAgentResult {
  reply: string
  device_draft: Record<string, unknown> | null
  is_complete: boolean
}

export class AiAgentService {
  async sendMessage(params: {
    message: string
    image?: string
    history: AiAgentMessage[]
  }): Promise<AiAgentResult> {
    const userMessage: ModelMessage = {
      role: 'user',
      content: params.image
        ? [
            {
              type: 'image',
              image: params.image,
              mediaType: 'image/jpeg',
            },
            { type: 'text', text: params.message },
          ]
        : [{ type: 'text', text: params.message }],
    }

    const { text: replyText } = await generateText({
      model: openai('gpt-5.4-nano'),
      maxOutputTokens: 1024,
      system: SYSTEM_PROMPT,
      messages: [
        ...params.history.map<ModelMessage>((h) => ({
          role: h.role,
          content: h.content,
        })),
        userMessage,
      ],
    })

    const listingDataMatch = replyText.match(/<listing_data>([\s\S]*?)<\/listing_data>/)
    let deviceDraft: Record<string, unknown> | null = null
    if (listingDataMatch?.[1]) {
      try {
        deviceDraft = JSON.parse(listingDataMatch[1].trim()) as Record<string, unknown>
      } catch {
        throw new AppError('AI returned invalid listing JSON', 502, 'AI_INVALID_RESPONSE')
      }
    }

    return {
      reply: replyText.replace(/<listing_data>[\s\S]*?<\/listing_data>/, '').trim(),
      device_draft: deviceDraft,
      is_complete: deviceDraft !== null,
    }
  }
}

export const aiAgentService = new AiAgentService()
