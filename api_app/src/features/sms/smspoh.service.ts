import { env } from '../../config/env'
import { AppError } from '../../shared/errors/app-error'
import { logger } from '../../shared/utils/logger'

const SMSPOH_SEND_URL = 'https://v3.smspoh.com/api/rest/send'

export interface SmsPohSendInput {
  to: string
  message: string
  clientReference?: string
}

export interface SmsPohSendResult {
  messageId: string
  status: string
}

export class SmsPohService {
  private readonly authHeader: string

  constructor() {
    const token = Buffer.from(
      `${env.SMSPOH_API_KEY}:${env.SMSPOH_API_SECRET}`,
    ).toString('base64')
    this.authHeader = `Bearer ${token}`
  }

  async send(input: SmsPohSendInput): Promise<SmsPohSendResult> {
    const body: Record<string, unknown> = {
      to: input.to,
      message: input.message,
      from: env.SMSPOH_SENDER_ID,
    }
    if (input.clientReference) body.clientReference = input.clientReference

    let response: Response
    try {
      response = await fetch(SMSPOH_SEND_URL, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: this.authHeader,
        },
        body: JSON.stringify(body),
      })
    } catch (err) {
      logger.error({ err }, 'SMSPoh request failed')
      throw new AppError('Failed to reach SMS provider', 502)
    }

    const text = await response.text()
    if (!response.ok) {
      logger.error(
        { status: response.status, body: text },
        'SMSPoh returned non-2xx',
      )
      throw new AppError(
        `SMS provider error (${response.status})`,
        502,
      )
    }

    let parsed: unknown
    try {
      parsed = JSON.parse(text)
    } catch {
      throw new AppError('SMS provider returned non-JSON response', 502)
    }

    const message = (parsed as { messages?: Array<Record<string, unknown>> })
      .messages?.[0]
    if (!message) {
      throw new AppError('SMS provider returned no message data', 502)
    }
    return {
      messageId: String(message.messageId ?? ''),
      status: String(message.status ?? ''),
    }
  }
}

export const smsPohService = new SmsPohService()
