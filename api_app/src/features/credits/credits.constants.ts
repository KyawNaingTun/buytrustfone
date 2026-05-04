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

export const CreditCosts = {
  safeTradingBuyer: 50,
  safeTradingSeller: 100,
  featuredListing: 80,
  listingRenewal: 30,
  verifiedSellerBadge: 200,
  urgentBadge: 40,
} as const

export const LOW_BALANCE_THRESHOLD = 50
