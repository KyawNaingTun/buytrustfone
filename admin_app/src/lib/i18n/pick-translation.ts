export type TranslationRow = {
  lang_code: string
  name: string
  description?: string | null
}

export const ADMIN_LANGS = ['en', 'my'] as const
export type AdminLang = (typeof ADMIN_LANGS)[number]
export const DEFAULT_ADMIN_LANG: AdminLang = 'en'

export function pickTranslation<T extends TranslationRow>(
  rows: T[] | null | undefined,
  lang: string = DEFAULT_ADMIN_LANG,
): T | undefined {
  if (!rows || rows.length === 0) return undefined
  return (
    rows.find((r) => r.lang_code === lang) ??
    rows.find((r) => r.lang_code === DEFAULT_ADMIN_LANG)
  )
}

export function pickName(
  rows: TranslationRow[] | null | undefined,
  fallback: string,
  lang: string = DEFAULT_ADMIN_LANG,
): string {
  return pickTranslation(rows, lang)?.name ?? fallback
}
