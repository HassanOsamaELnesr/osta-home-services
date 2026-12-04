<p align="center">
  <img src="docs/banner.png" alt="Osta — Skilled hands, on time. Book vetted plumbers, electricians and cleaners in Egypt." width="100%">
</p>

<p align="center">
  <a href="https://hassanosamaelnesr.github.io/osta-home-services/"><b>▶ Live web demo</b></a> ·
  <a href="https://github.com/HassanOsamaELnesr/osta-home-services/releases/latest/download/osta-v1.0.0.apk"><b>⬇ Download APK</b></a> ·
  <a href="DESIGN.md">Design system</a> ·
  <a href="PRODUCT.md">Product brief</a>
</p>

<p align="center">
  <a href="https://github.com/HassanOsamaELnesr/osta-home-services/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/HassanOsamaELnesr/osta-home-services/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/HassanOsamaELnesr/osta-home-services/actions/workflows/pages.yml"><img alt="Web demo" src="https://github.com/HassanOsamaELnesr/osta-home-services/actions/workflows/pages.yml/badge.svg"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-Android%20·%20iOS%20·%20Web-0E5A47">
  <img alt="Languages" src="https://img.shields.io/badge/العربية%20%2B%20English-RTL-E8601C">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-14211D">
</p>

# Osta · أسطى

**Osta** is a bilingual home-services marketplace app for Egypt. Households book a vetted
plumber, electrician, cleaner, AC technician, carpenter or painter in two taps, see the
price **before** anyone rings the bell, and follow the visit live.

> *Osta* (أسطى) is what Egyptians call a master tradesperson — the plumber you trust.

**Demo login:** `demo@demo.com` / `demo1234` (or tap **Use demo account**).

## Screenshots

Captured from the real web build in Chromium by the CI screenshot job
(`tool/shoot_web.mjs`: phone 390×844 @3x and tablet 834×1194 @2x, light/dark,
English/Arabic) and framed by `tool/frame_screenshots.py`. Any screen can be
opened directly in the demo, e.g. `?shot=pro&lang=ar&theme=dark`.

| English · light | English · dark |
|---|---|
| ![English light](docs/gallery_en_light.png) | ![English dark](docs/gallery_en_dark.png) |
| **العربية · فاتح** | **العربية · داكن** |
| ![Arabic light](docs/gallery_ar_light.png) | ![Arabic dark](docs/gallery_ar_dark.png) |

**Main flow** — home → plumbing → pro → pick a window → booked → live tracker:

<p align="center"><img src="docs/flow.gif" alt="Booking flow animation" width="320"></p>

All 40 phone shots and the tablet layouts live in [`docs/screenshots`](docs/screenshots).

<details>
<summary>Design comp (used for the visual review before the screens were built)</summary>

![Design comp: home in English light, pro profile in Arabic dark, booking in English light](docs/design_comp.png)
</details>

## Features

- **Onboarding & auth** — three-step intro, sign in / sign up with friendly errors, one-tap demo account.
- **Discover** — six categories, search in Arabic or English, filters (available today, 4.8+, verified), skeleton loading, empty and error states, pull to refresh.
- **Pro profiles** — verified and *Top pro* badges, rating, jobs done, years, response time, services with fixed starting prices, neighbours' reviews.
- **Booking** — service → 14-day strip → two-hour arrival windows (taken slots shown, double booking prevented) → saved or new address → notes → itemised upfront estimate.
- **Live tracker** — requested → confirmed → on the way → working → done, with push notifications in Firebase mode. Free cancellation until the osta is on the way.
- **Ratings** — stars, quick tags and a comment; feeds the pro's reviews.
- **Profile** — saved addresses, language (English / العربية), theme (system / light / dark), visit-update toggle, Osta Plus upsell, About with credits.
- **RTL done right** — mirrored layouts, directional icons and shimmer, Arabic-first typography (IBM Plex Sans Arabic), Arabic copy written for Egyptian readers.
- **Accessible** — WCAG AA contrast, 48 dp targets, Semantics labels, text scaling, reduced-motion support.
- **Responsive** — phone layout, tablet grid, and a side rail on wide web screens.

## Tech stack

| Layer | Choice |
|---|---|
| App | Flutter (Android, iOS, Web), Material 3 as plumbing with a fully custom theme |
| State | Riverpod 2 (`Notifier`, `FutureProvider.family`, `StreamProvider`) |
| Backend | Firebase Auth, Cloud Firestore, Cloud Messaging + a Cloud Function for status pushes |
| Demo mode | In-memory repository with seeded Cairo data and a simulated visit lifecycle |
| Quality | Unit + widget tests, golden screenshot tests, `flutter analyze`, `dart format` |
| CI/CD | GitHub Actions: tests, screenshots, release APK, GitHub Pages web demo |

```
lib/
  core/        config, bilingual copy (l10n.dart), theme tokens + ThemeData
  data/        models, repository interface, demo + Firebase implementations, seed data, scheduling rules
  state/       Riverpod providers (settings, auth, catalogue, bookings)
  ui/widgets/  Osta component library (buttons, cards, chips, skeletons, timeline, slot grid…)
  ui/screens/  onboarding, auth, home, pros, pro, booking, success, bookings, detail, profile, about
```

## Design system (summary)

Full spec in [DESIGN.md](DESIGN.md).

- **Direction — "Workshop paper":** warm paper canvas, bottle-green brand, tangerine *tool-tape* accent. Calm and trustworthy, because you're letting a stranger into your home.
- **Color:** `#F5F1E8` canvas · `#0E5A47` brand · `#E8601C` accent · `#14211D` ink, with a matching dark palette. Every text pair passes WCAG AA.
- **Type:** Bricolage Grotesque for Latin headings, IBM Plex Sans Arabic for everything else and all Arabic. Zero tracking and extra line height in Arabic.
- **Shape:** 4-pt spacing, radii 10 / 16 / 24 / pill, hairline borders instead of Material shadows.
- **Motion:** press-scale with haptics, 40 ms list stagger, Hero avatars, RTL-aware shared-axis page transitions, a drawn-in success check, and a breathing "live" dot. All of it collapses under reduced motion.
- **Brand:** hex-nut mark (`assets/brand`), adaptive launcher icon, native splash, store feature graphic (`docs/feature_graphic.png`).

## Run it

```bash
git clone https://github.com/HassanOsamaELnesr/osta-home-services.git
cd osta-home-services
./tool/bootstrap.sh          # generates android/ios/web runners, icons and splash
flutter run                  # demo mode, no backend needed
flutter test --exclude-tags screenshots
```

The native runner folders aren't committed. `tool/bootstrap.sh` generates them with your installed Flutter version and applies the app name, `minSdk 23`, the icons and the splash, so the project never drifts from the SDK.

### Firebase mode

1. Create a Firebase project, enable **Email/Password** auth, **Cloud Firestore** and **Cloud Messaging**.
2. Add an Android app (`tc.gt.elevate.osta`), plus iOS/Web if needed.
3. `cp config/firebase.example.json config/firebase.json` and fill in your keys. The file is git-ignored.
4. Deploy the rules and the push function:
   ```bash
   firebase deploy --only firestore:rules
   cd functions && npm install && firebase deploy --only functions
   ```
5. Run with `flutter run --dart-define-from-file=config/firebase.json`.
   The first launch seeds the `pros` catalogue if it's empty. After that, tighten the `pros` write rule.

If Firebase is misconfigured, the app falls back to demo mode instead of crashing.

## Pricing

| Plan | For | EGP | USD |
|---|---|---|---|
| Free | Customers | 0 + 15 EGP booking fee | 0 |
| **Osta Plus** | Customers | 79 / month · 790 / year | $1.99 / month · $19 / year |
| Starter | Pros | 0 (15% commission) | 0 |
| **Pro** | Pros | 299 / month (8% commission) | $6 / month |
| **Crew** | Teams ≤ 5 | 899 / month (5% commission) | $18 / month |
| White-label | Developers & compounds | 25,000 setup + 2,500 / month | $500 + $50 / month |

## Roadmap

- [ ] Pro-side app: accept jobs, update status, earnings
- [ ] Payments: Paymob cards, Fawry, wallets; in-app tipping
- [ ] In-app chat and photo upload of the problem
- [ ] Live map tracking for "on the way"
- [ ] Warranty claims and re-visit booking
- [ ] Compound / property-manager accounts (bulk booking, invoices)
- [ ] Alexandria and Delta cities

## Credits

Designed and built by **Hassan Osama Elnesr** — [Elevate](https://elevate.gt.tc).
Fonts: IBM Plex Sans Arabic and Bricolage Grotesque (SIL OFL 1.1).

© 2026 Hassan Osama Elnesr — Elevate · [MIT License](LICENSE)
