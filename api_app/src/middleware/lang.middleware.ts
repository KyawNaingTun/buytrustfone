import type { Request, Response, NextFunction } from 'express'

const SUPPORTED = new Set(['en', 'my'])
const DEFAULT_LANG = 'en'

export function langMiddleware(req: Request, _res: Response, next: NextFunction) {
  const queryLang = typeof req.query.lang === 'string' ? req.query.lang : undefined
  const headerLang = req.headers['accept-language']
  const candidate =
    queryLang ?? (typeof headerLang === 'string' ? headerLang.split(',')[0] : undefined)
  const code = candidate?.trim().toLowerCase().split('-')[0] ?? DEFAULT_LANG
  req.lang = SUPPORTED.has(code) ? code : DEFAULT_LANG
  next()
}
