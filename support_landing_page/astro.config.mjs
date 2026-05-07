// @ts-check
import { defineConfig } from "astro/config";
import mdx from "@astrojs/mdx";
import sitemap from "@astrojs/sitemap";
import cloudflare from "@astrojs/cloudflare";
import tailwindcss from "@tailwindcss/vite";

// https://astro.build/config
export default defineConfig({
  site: "https://support.trustfone.app",
  integrations: [mdx(), sitemap()],
  adapter: cloudflare({
    platformProxy: {
      enabled: true,
    },
  }),
  // Burmese is the default and primary audience; English is offered as a
  // second locale. URLs always carry the prefix, e.g. /my/faq, /en/faq —
  // see prefixDefaultLocale below.
  i18n: {
    defaultLocale: "my",
    locales: ["my", "en"],
    routing: {
      prefixDefaultLocale: true,
      redirectToDefaultLocale: true,
    },
  },
  // The bare `/` URL needs to land somewhere — send it to the default
  // locale's home so visitors don't see a 404 if `redirectToDefaultLocale`
  // doesn't fire on the static path.
  redirects: {
    "/": "/my/",
  },
  vite: {
    plugins: [tailwindcss()],
  },
});
