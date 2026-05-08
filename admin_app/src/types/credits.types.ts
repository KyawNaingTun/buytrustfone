export const TOPUP_STATUSES = [
  'pending',
  'approved',
  'rejected',
] as const

export type TopupStatus = (typeof TOPUP_STATUSES)[number]

export const PAYMENT_METHODS = [
  'kbzpay',
  'wavemoney',
  'mpt',
  'mytel',
  'ooredoo',
  'cash',
  'agent',
] as const

export type PaymentMethod = (typeof PAYMENT_METHODS)[number]

export const PAYMENT_METHOD_LABELS: Record<PaymentMethod, string> = {
  kbzpay: 'KBZPay',
  wavemoney: 'Wave Money',
  mpt: 'MPT Money',
  mytel: 'Mytel Pay',
  ooredoo: 'Ooredoo Money',
  cash: 'Cash',
  agent: 'Cash agent',
}

export interface UserSummary {
  id: string
  name: string | null
  avatar_url: string | null
}

export interface PackageSummary {
  id: string
  name: string
  credits: number
  bonus: number
  price_mmk: number
}

export interface TopupRequestListItem {
  id: string
  user_id: string
  package_id: string | null
  credits: number
  amount_mmk: number
  payment_method: PaymentMethod | string
  payment_ref: string | null
  screenshot_url: string | null
  status: TopupStatus
  approved_by: string | null
  approved_at: string | null
  rejected_at: string | null
  note: string | null
  created_at: string | null
  user: UserSummary | null
  package: PackageSummary | null
}

export interface CreditPackage {
  id: string
  name: string
  name_my: string
  credits: number
  bonus: number
  price_mmk: number
  is_active: boolean
  sort_order: number | null
  created_at: string | null
}

export interface CreditSpendRate {
  key: string
  amount: number
  label: string
  description: string | null
  updated_at: string | null
  updated_by: string | null
}

export interface CreditEarningRule {
  key: string
  amount: number
  label: string
  description: string | null
  is_active: boolean
  sort_order: number
  updated_at: string | null
  updated_by: string | null
}
