import type { Request, Response } from 'express'
import { env } from '../../config/env'
import { ValidationError } from '../../shared/errors/http-errors'
import {
  WebhookVerificationError,
  verifyStandardWebhook,
} from '../../shared/utils/standard-webhooks'
import { logger } from '../../shared/utils/logger'
import { authHooksService } from './auth-hooks.service'
import { sendSmsHookPayloadSchema } from './auth-hooks.schema'

export class AuthHooksController {
  sendSms = async (req: Request, res: Response) => {
    if (!Buffer.isBuffer(req.body)) {
      throw new ValidationError('send-sms-hook requires raw body')
    }

    try {
      verifyStandardWebhook({
        rawBody: req.body,
        headers: req.headers,
        secret: env.SUPABASE_AUTH_SMS_HOOK_SECRET,
      })
    } catch (err) {
      if (err instanceof WebhookVerificationError) {
        logger.warn({ err: err.message }, 'send-sms-hook signature rejected')
        res.status(401).json({
          error: { http_code: 401, message: 'Invalid webhook signature' },
        })
        return
      }
      throw err
    }

    let payloadJson: unknown
    try {
      payloadJson = JSON.parse(req.body.toString('utf8'))
    } catch {
      throw new ValidationError('send-sms-hook payload is not valid JSON')
    }

    const parsed = sendSmsHookPayloadSchema.safeParse(payloadJson)
    if (!parsed.success) {
      logger.warn(
        { issues: parsed.error.flatten() },
        'send-sms-hook payload validation failed',
      )
      throw new ValidationError('send-sms-hook payload is invalid')
    }

    try {
      await authHooksService.sendOtpSms({
        userId: parsed.data.user.id,
        phone: parsed.data.user.phone,
        otp: parsed.data.sms.otp,
      })
      res.status(200).json({})
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Unknown SMS error'
      logger.error({ err }, 'send-sms-hook failed to dispatch SMS')
      res.status(500).json({
        error: { http_code: 500, message },
      })
    }
  }
}
