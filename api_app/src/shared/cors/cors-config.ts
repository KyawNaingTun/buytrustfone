import type { CorsOptions } from 'cors'
import { env } from '../../config/env'
import { logger } from '../utils/logger'

export interface OriginMatcher {
  /** When true, every origin is allowed (intended for dev only). */
  allowAll: boolean
  /** Exact origin strings: `https://admin.foo.com`, `http://localhost:3001`. */
  exact: Set<string>
  /** Subdomain wildcards compiled to regex: `*.foo.com`. */
  wildcards: RegExp[]
}

const REGEX_ESCAPE = /[.+?^${}()|[\]\\]/g

/**
 * Parse a comma-separated origin list into a {@link OriginMatcher}.
 * Empty input → matcher that rejects everything (caller can layer on a
 * dev-only "echo back" fallback if it likes).
 */
export function parseOriginList(raw: string): OriginMatcher {
  const matcher: OriginMatcher = {
    allowAll: false,
    exact: new Set(),
    wildcards: [],
  }

  for (const tok of raw.split(',').map((s) => s.trim()).filter(Boolean)) {
    if (tok === '*') {
      matcher.allowAll = true
      continue
    }

    if (tok.startsWith('*.')) {
      const domain = tok.slice(2)
      // Match `<scheme>://<sub>.<domain>(:<port>)?`. Subdomain segment is one
      // label only — `*.foo.com` does NOT match `a.b.foo.com`. If you want
      // multi-level subdomains, list them explicitly.
      const escapedDomain = domain.replace(REGEX_ESCAPE, '\\$&')
      matcher.wildcards.push(
        new RegExp(`^https?:\\/\\/[^./]+\\.${escapedDomain}(?::\\d+)?$`),
      )
      continue
    }

    matcher.exact.add(tok)
  }

  return matcher
}

/** True when `origin` is allowed by `matcher`. */
export function isOriginAllowed(
  origin: string,
  matcher: OriginMatcher,
): boolean {
  if (matcher.allowAll) return true
  if (matcher.exact.has(origin)) return true
  return matcher.wildcards.some((re) => re.test(origin))
}

/**
 * Build the {@link CorsOptions} the app passes to `cors()`. Reads from
 * env at call time so changing env between tests works cleanly.
 *
 * Behaviour:
 *  - Requests with no `Origin` header (curl, server-to-server, same-origin)
 *    pass through.
 *  - Configured origins use exact / wildcard matching.
 *  - Dev-only convenience: if NODE_ENV=development AND no origin list is
 *    configured, every origin is echoed back (logs a warning at boot).
 *  - Blocked origins are logged at WARN so it's obvious why a browser call
 *    is failing.
 */
export function createCorsOptions(): CorsOptions {
  const isDev = env.NODE_ENV === 'development'
  const raw = env.CORS_ALLOWED_ORIGINS ?? env.ALLOWED_ORIGINS ?? ''
  const matcher = parseOriginList(raw)
  const devEchoAll = isDev && raw.trim().length === 0

  if (devEchoAll) {
    logger.warn(
      'CORS: NODE_ENV=development and no CORS_ALLOWED_ORIGINS set — ' +
        'echoing back any request origin. Set CORS_ALLOWED_ORIGINS to silence this.',
    )
  } else if (env.ALLOWED_ORIGINS && !env.CORS_ALLOWED_ORIGINS) {
    logger.warn(
      'CORS: ALLOWED_ORIGINS is deprecated. Rename to CORS_ALLOWED_ORIGINS in your env.',
    )
  }

  const methods = env.CORS_ALLOWED_METHODS.split(',')
    .map((m) => m.trim())
    .filter(Boolean)
  const allowedHeaders = env.CORS_ALLOWED_HEADERS.split(',')
    .map((h) => h.trim())
    .filter(Boolean)

  return {
    origin(requestOrigin, callback) {
      // Same-origin / non-browser callers omit Origin entirely — let them through.
      if (!requestOrigin) return callback(null, true)

      if (devEchoAll || isOriginAllowed(requestOrigin, matcher)) {
        return callback(null, true)
      }

      logger.warn({ origin: requestOrigin }, 'CORS blocked request')
      callback(null, false)
    },
    credentials: env.CORS_CREDENTIALS,
    methods,
    allowedHeaders,
    maxAge: env.CORS_MAX_AGE,
    optionsSuccessStatus: 204,
  }
}
