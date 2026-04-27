import { createHmac, timingSafeEqual } from 'node:crypto'

/**
 * Verifies a Standard Webhooks signature
 * (https://www.standardwebhooks.com/), the format Supabase uses for
 * its auth hooks.
 *
 * Headers:
 *   webhook-id         — opaque message id
 *   webhook-timestamp  — Unix seconds when the message was sent
 *   webhook-signature  — space-separated list of `v1,<base64-hmac-sha256>`
 *
 * Signed content: `${id}.${timestamp}.${rawBody}` (UTF-8 string).
 *
 * The secret is supplied as `v1,whsec_<base64-key>` — we strip the prefix
 * and base64-decode the remainder to obtain the HMAC key bytes.
 *
 * Throws if any signature in the header matches; never reveals which one.
 */
export class WebhookVerificationError extends Error {
  constructor(message: string) {
    super(message)
    this.name = 'WebhookVerificationError'
  }
}

const DEFAULT_TOLERANCE_SECONDS = 5 * 60

export function verifyStandardWebhook(params: {
  rawBody: string | Buffer
  headers: Record<string, string | string[] | undefined>
  secret: string
  toleranceSeconds?: number
}): void {
  const { rawBody, headers, secret } = params
  const tolerance = params.toleranceSeconds ?? DEFAULT_TOLERANCE_SECONDS

  const id = readHeader(headers, 'webhook-id')
  const timestamp = readHeader(headers, 'webhook-timestamp')
  const signatureHeader = readHeader(headers, 'webhook-signature')

  if (!id || !timestamp || !signatureHeader) {
    throw new WebhookVerificationError('Missing webhook signature headers')
  }

  const tsSeconds = Number.parseInt(timestamp, 10)
  if (!Number.isFinite(tsSeconds)) {
    throw new WebhookVerificationError('Invalid webhook timestamp')
  }
  const ageSeconds = Math.abs(Math.floor(Date.now() / 1000) - tsSeconds)
  if (ageSeconds > tolerance) {
    throw new WebhookVerificationError('Webhook timestamp out of tolerance')
  }

  const key = decodeSecret(secret)
  const bodyString = Buffer.isBuffer(rawBody) ? rawBody.toString('utf8') : rawBody
  const signedPayload = `${id}.${timestamp}.${bodyString}`
  const expected = createHmac('sha256', key).update(signedPayload).digest()

  const presented = signatureHeader.split(' ')
  for (const sig of presented) {
    const [version, b64] = sig.split(',', 2)
    if (version !== 'v1' || !b64) continue
    const candidate = safeBase64Decode(b64)
    if (!candidate) continue
    if (candidate.length === expected.length && timingSafeEqual(candidate, expected)) {
      return
    }
  }

  throw new WebhookVerificationError('No valid webhook signature found')
}

function readHeader(
  headers: Record<string, string | string[] | undefined>,
  name: string,
): string | undefined {
  const value = headers[name] ?? headers[name.toLowerCase()]
  if (Array.isArray(value)) return value[0]
  return value
}

function decodeSecret(secret: string): Buffer {
  const stripped = secret.startsWith('v1,whsec_')
    ? secret.slice('v1,whsec_'.length)
    : secret.startsWith('whsec_')
      ? secret.slice('whsec_'.length)
      : secret
  return Buffer.from(stripped, 'base64')
}

function safeBase64Decode(input: string): Buffer | null {
  try {
    return Buffer.from(input, 'base64')
  } catch {
    return null
  }
}
