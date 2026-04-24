class ContactInfoGuard {
  const ContactInfoGuard._();

  static final _phoneRegex = RegExp(r'(\+?[\d\s\-\(\)]{9,15})');
  static final _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  );
  static final _lineIdRegex = RegExp(
    r'\bline\s*id\s*[:\-]?\s*\S+',
    caseSensitive: false,
  );
  static final _telegramRegex = RegExp(
    r'\bt\.me\/\S+|\btelegram\s*[:\-]?\s*\S+',
    caseSensitive: false,
  );

  static bool hasContactInfo(String message) {
    return _phoneRegex.hasMatch(message) ||
        _emailRegex.hasMatch(message) ||
        _lineIdRegex.hasMatch(message) ||
        _telegramRegex.hasMatch(message);
  }

  static String redact(String message) {
    return message
        .replaceAll(_phoneRegex, '[phone removed]')
        .replaceAll(_emailRegex, '[email removed]')
        .replaceAll(_lineIdRegex, '[Line ID removed]')
        .replaceAll(_telegramRegex, '[Telegram removed]');
  }
}
