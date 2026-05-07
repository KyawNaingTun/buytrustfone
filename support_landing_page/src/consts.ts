// Global brand + nav config. Imported by every page.

export const SITE_TITLE = "Trustfone Support";
export const SITE_DESCRIPTION =
  "Help, FAQs, policies, and product knowledge for the Trustfone marketplace.";

export const BRAND = {
  name: "Trustfone",
  tagline: "Trusted second-hand mobile marketplace.",
  appUrl: "https://trustfone.app",
  // Inboxes / handles surfaced in the contact section. Replace placeholders
  // before launch.
  supportEmail: "support@buytrustfone.com",
  privacyEmail: "privacy@buytrustfone.com",
  // Year used in the footer copyright. Keep ISO year so it matches builds.
  year: new Date().getUTCFullYear(),
} as const;

export interface NavItem {
  /** i18n key looked up via useTranslations(lang). */
  labelKey: string;
  /** Locale-relative path (no leading lang prefix); pages prefix at render time. */
  href: string;
}

export const PRIMARY_NAV: NavItem[] = [
  { labelKey: "nav.faq", href: "/faq" },
  { labelKey: "nav.knowledge", href: "/knowledge" },
  { labelKey: "nav.terms", href: "/terms" },
  { labelKey: "nav.privacy", href: "/privacy" },
];

export const FOOTER_NAV: NavItem[] = [
  { labelKey: "footer.aboutTrustfone", href: "/about" },
  { labelKey: "nav.faq", href: "/faq" },
  { labelKey: "footer.knowledgeBase", href: "/knowledge" },
  { labelKey: "footer.tos", href: "/terms" },
  { labelKey: "footer.privacyPolicy", href: "/privacy" },
];
