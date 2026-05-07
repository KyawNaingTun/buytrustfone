import { glob } from "astro/loaders";
import { defineCollection } from "astro:content";
import { z } from "astro/zod";
import { CATEGORY_IDS } from "./lib/categories";

const categoryEnum = z.enum(CATEGORY_IDS);

/**
 * FAQ entries, organised as `src/content/faqs/<lang>/<slug>.md`. The
 * language is derived from the entry id's first path segment at read time
 * (no `lang` field needed in frontmatter).
 */
const faqs = defineCollection({
  loader: glob({ base: "./src/content/faqs", pattern: "**/*.{md,mdx}" }),
  schema: z.object({
    question: z.string(),
    category: categoryEnum,
    order: z.number().int().default(100),
    updatedDate: z.coerce.date().optional(),
  }),
});

/**
 * Knowledge-base articles. Same convention as FAQs:
 * `src/content/articles/<lang>/<slug>.md`. The slug under `<lang>/` is what
 * appears in the URL — `/my/knowledge/<slug>` and `/en/knowledge/<slug>`.
 */
const articles = defineCollection({
  loader: glob({ base: "./src/content/articles", pattern: "**/*.{md,mdx}" }),
  schema: z.object({
    title: z.string(),
    summary: z.string(),
    category: categoryEnum,
    pubDate: z.coerce.date(),
    updatedDate: z.coerce.date().optional(),
    minutesToRead: z.number().int().positive().optional(),
  }),
});

/**
 * Long-form static pages (Terms, Privacy, About). Filed as
 * `src/content/pages/<lang>/<slug>.md` and rendered by the matching
 * `src/pages/[lang]/<slug>.astro` template, which only does layout — the
 * body lives entirely in markdown so editors can update copy without
 * touching .astro files.
 */
const pages = defineCollection({
  loader: glob({ base: "./src/content/pages", pattern: "**/*.{md,mdx}" }),
  schema: z.object({
    title: z.string(),
    eyebrow: z.string().optional(),
    summary: z.string().optional(),
    lastUpdated: z.coerce.date().optional(),
  }),
});

export const collections = { faqs, articles, pages };
