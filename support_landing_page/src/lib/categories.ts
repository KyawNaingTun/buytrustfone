// Category vocabulary shared by FAQs and articles. Lives in its own file
// (not content.config.ts) because the Cloudflare adapter can't follow extra
// non-collection exports out of the content config.

export const CATEGORY_IDS = [
  "getting-started",
  "buying",
  "selling",
  "safe-trading",
  "credits",
  "account",
] as const;

export type Category = (typeof CATEGORY_IDS)[number];

export const CATEGORY_LABELS: Record<Category, string> = {
  "getting-started": "Getting started",
  buying: "Buying",
  selling: "Selling",
  "safe-trading": "Safe Trading",
  credits: "Credits & top-ups",
  account: "Account & profile",
};
