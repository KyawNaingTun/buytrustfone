// Locale config + dictionary. The dictionary is intentionally flat (dot-keyed)
// so callers do `t("home.heroHeadline")`, with English as the implicit
// fallback when a Burmese key is missing.

import { CATEGORY_LABELS as EN_CATEGORY_LABELS } from "./categories";
import type { Category } from "./categories";

export const LOCALES = ["my", "en"] as const;
export type Locale = (typeof LOCALES)[number];
export const DEFAULT_LOCALE: Locale = "my";

export const LOCALE_LABELS: Record<Locale, string> = {
  my: "မြန်မာ",
  en: "English",
};

/** ISO language tags used on `<html lang="…">`. */
export const HTML_LANG: Record<Locale, string> = {
  my: "my",
  en: "en",
};

type Dict = Record<string, string>;

const en: Dict = {
  // Header / footer
  "nav.faq": "FAQ",
  "nav.knowledge": "Knowledge",
  "nav.terms": "Terms",
  "nav.privacy": "Privacy",
  "nav.openApp": "Open app",
  "nav.openMenu": "Open menu",
  "nav.support": "Support",
  "footer.help": "Help",
  "footer.contact": "Contact",
  "footer.contactGeneral": "General support",
  "footer.contactPrivacy": "Privacy & data requests",
  "footer.legal": "Trustfone. All rights reserved.",
  "footer.aboutTrustfone": "About Trustfone",
  "footer.knowledgeBase": "Knowledge base",
  "footer.tos": "Terms of Service",
  "footer.privacyPolicy": "Privacy Policy",

  // Language switcher
  "lang.switch": "Language",

  // Home page
  "home.eyebrow": "Trustfone Support",
  "home.headline": "How can we help?",
  "home.lead":
    "Browse the FAQ, dive into the knowledge base, or read our policies. Can't find what you're looking for?",
  "home.emailUs": "Email us",
  "home.searchPlaceholder": "Search articles, e.g. Safe Trading, top-up…",
  "home.search": "Search",
  "home.cards.faq.title": "FAQ",
  "home.cards.faq.desc":
    "Quick answers to the questions buyers and sellers ask most.",
  "home.cards.kb.title": "Knowledge base",
  "home.cards.kb.desc":
    "How-tos, walkthroughs, and tips on getting the most from Trustfone.",
  "home.cards.terms.title": "Terms of Service",
  "home.cards.terms.desc": "The rules that govern how you use Trustfone.",
  "home.cards.privacy.title": "Privacy Policy",
  "home.cards.privacy.desc":
    "What data we collect, why, and how we keep it safe.",
  "home.cards.open": "Open",
  "home.browseByCategory": "Browse FAQ by category",
  "home.browseByCategoryDesc":
    "Jump straight to questions about a specific area of the app.",
  "home.viewAllFaqs": "View all FAQs →",
  "home.latestArticles": "Latest articles",
  "home.seeAll": "See all →",

  // FAQ page
  "faq.eyebrow": "FAQ",
  "faq.title": "Frequently Asked Questions",
  "faq.lead": "answers across",
  "faq.leadCategories": "categories. Tap a question to expand the answer.",
  "faq.empty": "No questions in this category yet.",
  "faq.stillStuck": "Still need help?",
  "faq.replyTime": "Our team usually replies within one business day.",
  "faq.contactSupport": "Contact support",

  // Knowledge base
  "kb.eyebrow": "Knowledge base",
  "kb.title": "Guides & how-tos",
  "kb.lead":
    "Long-form articles covering Safe Trading, top-ups, listing tips, and more.",
  "kb.searchLabel": "Search articles",
  "kb.searchPlaceholder": "Search this knowledge base…",
  "kb.empty": "No articles yet — check back soon.",
  "kb.noResults": "No matches. Try a broader keyword or",
  "kb.checkFaq": "check the FAQ",
  "kb.minRead": "min read",
  "kb.back": "Back to Knowledge base",
  "kb.published": "Published",
  "kb.updated": "Updated",

  // Generic
  "page.lastUpdated": "Last updated",
  "page.legalEyebrow": "Legal",
  "page.aboutEyebrow": "About",
};

const my: Dict = {
  // Header / footer
  "nav.faq": "မေးခွန်းများ",
  "nav.knowledge": "လမ်းညွှန်",
  "nav.terms": "စည်းကမ်း",
  "nav.privacy": "ကိုယ်ရေးအချက်အလက်",
  "nav.openApp": "App ဖွင့်ပါ",
  "nav.openMenu": "မီနူး ဖွင့်ပါ",
  "nav.support": "အကူအညီ",
  "footer.help": "အကူအညီ",
  "footer.contact": "ဆက်သွယ်ရန်",
  "footer.contactGeneral": "ယေဘုယျအကူအညီ",
  "footer.contactPrivacy": "ကိုယ်ရေးအချက်အလက် တောင်းဆိုမှု",
  "footer.legal": "Trustfone. မူပိုင်ခွင့်များ ကာကွယ်ထားသည်။",
  "footer.aboutTrustfone": "Trustfone အကြောင်း",
  "footer.knowledgeBase": "ကူညီရေးလမ်းညွှန်",
  "footer.tos": "ဝန်ဆောင်မှု စည်းကမ်း",
  "footer.privacyPolicy": "ကိုယ်ရေးအချက်အလက် မူဝါဒ",

  // Language switcher
  "lang.switch": "ဘာသာစကား",

  // Home page
  "home.eyebrow": "Trustfone အကူအညီ",
  "home.headline": "ဘယ်လို ကူညီပေးရမလဲ?",
  "home.lead":
    "FAQ ကို ကြည့်ပါ၊ လမ်းညွှန်များ ဖတ်ပါ၊ သို့မဟုတ် မူဝါဒများ ကို ဖတ်ပါ။ မတွေ့ရင်",
  "home.emailUs": "ကျွန်ုပ်တို့ထံ အီးမေးလ် ပို့ပါ",
  "home.searchPlaceholder":
    "ဆောင်းပါးများ ရှာရန်၊ ဥပမာ Safe Trading, ငွေဖြည့်ခြင်း…",
  "home.search": "ရှာရန်",
  "home.cards.faq.title": "မေးခွန်းများ",
  "home.cards.faq.desc": "ဝယ်သူ၊ ရောင်းသူများ မေးလေ့ရှိသော အဖြေများ။",
  "home.cards.kb.title": "ကူညီရေးလမ်းညွှန်",
  "home.cards.kb.desc":
    "Trustfone ကို ပိုမို အသုံးပြုနိုင်ရန် နည်းလမ်းများနှင့် အကြံပြုချက်များ။",
  "home.cards.terms.title": "ဝန်ဆောင်မှု စည်းကမ်း",
  "home.cards.terms.desc":
    "Trustfone ကို မည်သို့ အသုံးပြုရမည်ဆိုသည့် စည်းကမ်းများ။",
  "home.cards.privacy.title": "ကိုယ်ရေးအချက်အလက် မူဝါဒ",
  "home.cards.privacy.desc":
    "ကျွန်ုပ်တို့ ဘာဒေတာများ စုဆောင်းပြီး ဘယ်လို ကာကွယ်သလဲ။",
  "home.cards.open": "ဖွင့်ပါ",
  "home.browseByCategory": "FAQ ကို အမျိုးအစားအလိုက် ရှာဖွေပါ",
  "home.browseByCategoryDesc":
    "App ၏ သီးခြားအပိုင်းဆိုင်ရာ မေးခွန်းများကို တိုက်ရိုက်သွားပါ။",
  "home.viewAllFaqs": "FAQ အားလုံး ကြည့်ရန် →",
  "home.latestArticles": "နောက်ဆုံး ဆောင်းပါးများ",
  "home.seeAll": "အားလုံး ကြည့်ရန် →",

  // FAQ page
  "faq.eyebrow": "FAQ",
  "faq.title": "မေးလေ့ရှိသော မေးခွန်းများ",
  "faq.lead": "အဖြေများ",
  "faq.leadCategories":
    "အမျိုးအစားအတွင်း။ မေးခွန်းကို နှိပ်၍ အဖြေကို ကြည့်ပါ။",
  "faq.empty": "ဤအမျိုးအစားတွင် မေးခွန်း မရှိသေးပါ။",
  "faq.stillStuck": "နောက်ထပ် အကူအညီ လိုပါသလား?",
  "faq.replyTime": "ကျွန်ုပ်တို့ အဖွဲ့ ၁ ရက်အတွင်း ပြန်ဖြေပေးပါသည်။",
  "faq.contactSupport": "ဆက်သွယ်ပါ",

  // Knowledge base
  "kb.eyebrow": "ကူညီရေးလမ်းညွှန်",
  "kb.title": "လမ်းညွှန်များ နှင့် နည်းလမ်းများ",
  "kb.lead":
    "Safe Trading၊ ငွေဖြည့်ခြင်း၊ စာရင်းသွင်းနည်း အကြံပြုချက်များ နှင့် အခြားအရာများ ပါဝင်သော အသေးစိတ် ဆောင်းပါးများ။",
  "kb.searchLabel": "ဆောင်းပါး ရှာရန်",
  "kb.searchPlaceholder": "ဤလမ်းညွှန် ထဲတွင် ရှာဖွေပါ…",
  "kb.empty": "ဆောင်းပါးများ မရှိသေးပါ — မကြာမီ ပြန်လည်စစ်ဆေးပါ။",
  "kb.noResults": "မတွေ့ပါ။ ပိုပြီး ကျယ်ပြန့်သော စာသား စမ်းကြည့်ပါ၊ သို့မဟုတ်",
  "kb.checkFaq": "FAQ ကို ကြည့်ပါ",
  "kb.minRead": "မိနစ်",
  "kb.back": "ကူညီရေးလမ်းညွှန်သို့ ပြန်သွားရန်",
  "kb.published": "ထုတ်ဝေသည့်ရက်",
  "kb.updated": "ပြင်ဆင်သည့်ရက်",

  // Generic
  "page.lastUpdated": "နောက်ဆုံးပြင်ဆင်သည့်ရက်",
  "page.legalEyebrow": "ဥပဒေဆိုင်ရာ",
  "page.aboutEyebrow": "အကြောင်း",
};

const dictionaries: Record<Locale, Dict> = { en, my };

/** Returns a `t(key)` function bound to the requested locale. */
export function useTranslations(lang: Locale) {
  const primary = dictionaries[lang];
  const fallback = dictionaries.en;
  return (key: string): string => primary[key] ?? fallback[key] ?? key;
}

/** True if `value` is one of the configured locales. */
export function isLocale(value: unknown): value is Locale {
  return typeof value === "string" && (LOCALES as readonly string[]).includes(value);
}

/** Localised category labels — Burmese mirrors the English `CATEGORY_LABELS`. */
const MY_CATEGORY_LABELS: Record<Category, string> = {
  "getting-started": "စတင်ရန်",
  buying: "ဝယ်ယူခြင်း",
  selling: "ရောင်းချခြင်း",
  "safe-trading": "Safe Trading",
  credits: "ကရက်ဒစ် နှင့် ငွေဖြည့်",
  account: "အကောင့် နှင့် ပရိုဖိုင်",
};

export function categoryLabels(lang: Locale): Record<Category, string> {
  return lang === "my" ? MY_CATEGORY_LABELS : EN_CATEGORY_LABELS;
}

/**
 * Build a localized URL: `localePath("my", "/faq")` → `/my/faq`.
 * Centralised so callers don't have to remember the prefix convention.
 */
export function localePath(lang: Locale, path: string): string {
  const trimmed = path.startsWith("/") ? path.slice(1) : path;
  if (trimmed === "") return `/${lang}/`;
  return `/${lang}/${trimmed}`;
}

/**
 * Given the current pathname, return the equivalent path under `targetLang`.
 * Used by the language switcher.
 */
export function switchLocaleHref(
  pathname: string,
  currentLang: Locale,
  targetLang: Locale,
): string {
  const prefix = `/${currentLang}`;
  const rest = pathname.startsWith(prefix)
    ? pathname.slice(prefix.length)
    : pathname;
  return `/${targetLang}${rest || "/"}`;
}
