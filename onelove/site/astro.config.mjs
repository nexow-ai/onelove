import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://onelove.wtf',
  // _headers sets a CSP without 'unsafe-inline' for styles.
  build: { inlineStylesheets: 'never' },
});
