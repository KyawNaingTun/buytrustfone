export const CreditTransactionType = {
  purchase: 'purchase',
  spend: 'spend',
  refund: 'refund',
  bonus: 'bonus',
  adjustment: 'adjustment',
} as const

export type CreditTransactionTypeValue =
  (typeof CreditTransactionType)[keyof typeof CreditTransactionType]

export const CreditReferenceType = {
  device: 'device',
  safeTrading: 'safe_trading',
  package: 'package',
  verifiedSeller: 'verified_seller',
  topup: 'topup',
} as const

export type CreditReferenceTypeValue =
  (typeof CreditReferenceType)[keyof typeof CreditReferenceType]

export const TopupStatus = {
  pending: 'pending',
  approved: 'approved',
  rejected: 'rejected',
} as const

export type TopupStatusValue = (typeof TopupStatus)[keyof typeof TopupStatus]

export const PaymentMethod = {
  kbzpay: 'kbzpay',
  wavemoney: 'wavemoney',
  mpt: 'mpt',
  mytel: 'mytel',
  ooredoo: 'ooredoo',
  cash: 'cash',
  agent: 'agent',
} as const

export type PaymentMethodValue = (typeof PaymentMethod)[keyof typeof PaymentMethod]

/**
 * Per-feature spend rate keys. The amount for each key is stored in the
 * `credit_spend_rates` table and edited by admins; the API reads them
 * through {@link RatesService}. Defaults below are the fallback amounts
 * used if the row is missing — also used to seed the table on first run.
 */
export const CreditRateKey = {
  safeTradingBuyer: 'safe_trading_buyer',
  safeTradingSeller: 'safe_trading_seller',
  featuredListing: 'featured_listing',
  listingRenewal: 'listing_renewal',
  verifiedSellerBadge: 'verified_seller_badge',
  urgentBadge: 'urgent_badge',
} as const

export type CreditRateKeyValue =
  (typeof CreditRateKey)[keyof typeof CreditRateKey]

/** Fallback used when the DB row is missing or unreachable. */
export const DEFAULT_CREDIT_RATES: Record<CreditRateKeyValue, number> = {
  safe_trading_buyer: 50,
  safe_trading_seller: 100,
  featured_listing: 80,
  listing_renewal: 30,
  verified_seller_badge: 200,
  urgent_badge: 40,
}

export const LOW_BALANCE_THRESHOLD = 50
