const PATTERNS = {
  phone: /(\+?[\d\s\-\(\)]{9,15})/g,
  email: /[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}/gi,
  lineId: /\bline\s*id\s*[:\-]?\s*\S+/gi,
  telegram: /\bt\.me\/\S+|\btelegram\s*[:\-]?\s*\S+/gi,
  whatsapp: /\bwa\.me\/\S+|\bwhatsapp\s*[:\-]?\s*\S+/gi,
}

export function hasContactInfo(text: string): boolean {
  return Object.values(PATTERNS).some((re) => {
    re.lastIndex = 0
    return re.test(text)
  })
}

export function redactContactInfo(text: string): string {
  return text
    .replace(PATTERNS.phone, '[phone removed]')
    .replace(PATTERNS.email, '[email removed]')
    .replace(PATTERNS.lineId, '[Line ID removed]')
    .replace(PATTERNS.telegram, '[Telegram removed]')
    .replace(PATTERNS.whatsapp, '[WhatsApp removed]')
}
