// Captures README screenshots from the real web build (demo mode) in Chromium.
//   node tool/shoot_web.mjs http://localhost:8080/ shots
// Writes shots/phone/<NN_screen>_<lang>_<theme>.png, shots/tablet/…, shots/flow/NN.png
import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';

const base = process.argv[2] ?? 'http://localhost:8080/';
const out = process.argv[3] ?? 'shots';
const screens = ['onboarding', 'auth', 'home', 'pros', 'pro', 'booking', 'success', 'bookings', 'detail', 'profile'];
const name = (s) => `${String(screens.indexOf(s) + 1).padStart(2, '0')}_${s}`;
for (const d of ['phone', 'tablet', 'flow']) mkdirSync(`${out}/${d}`, { recursive: true });

const browser = await chromium.launch();

async function shoot(ctx, screen, lang, theme, path) {
  const page = await ctx.newPage();
  await page.goto(`${base}?shot=${screen}&lang=${lang}&theme=${theme}`, { waitUntil: 'networkidle', timeout: 120000 });
  // Let fonts load and entrance animations finish.
  await page.waitForTimeout(3500);
  await page.screenshot({ path });
  await page.close();
  console.log('shot', path);
}

const phone = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true });
const tablet = await browser.newContext({ viewport: { width: 834, height: 1194 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });

for (const lang of ['en', 'ar']) {
  for (const theme of ['light', 'dark']) {
    for (const s of screens) {
      await shoot(phone, s, lang, theme, `${out}/phone/${name(s)}_${lang}_${theme}.png`);
    }
    for (const s of ['home', 'pro', 'booking']) {
      await shoot(tablet, s, lang, theme, `${out}/tablet/${name(s)}_${lang}_${theme}.png`);
    }
  }
}

// Frames for the README GIF: the main booking flow.
const flow = ['home', 'pros', 'pro', 'booking', 'success', 'detail'];
for (let i = 0; i < flow.length; i++) {
  await shoot(phone, flow[i], 'en', 'light', `${out}/flow/${String(i + 1).padStart(2, '0')}.png`);
}

await browser.close();
