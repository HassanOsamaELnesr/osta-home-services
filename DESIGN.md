# Osta — Design system

## Brand

**Name:** Osta (أسطى). In Egyptian Arabic *osta* is the respectful word for a
master tradesperson: the plumber you trust, the electrician who "knows his
work". The name is the promise.

**Personality:** a trusted, quietly competent master. *Warm, exact, unhurried.*
Never cute and never corporate. It talks like a good foreman: short sentences,
real prices, clear times.

**Tagline:** EN "Skilled hands, on time." · AR «إيد شاطرة، في معادها».

## Moodboard (described)

- Kraft paper work orders, carbon-copy receipts, a carpenter's pencil line.
- Safety-orange tool tape wrapped around a green-enamel toolbox handle.
- Cairo's old tiled entrances: deep bottle green, warm plaster, brass.
- Swiss-style instruction plates: confident numerals, generous whitespace.

## Directions explored

| Direction | Idea | Verdict |
|-----------|------|---------|
| A. **Workshop paper** | Warm paper canvas, bottle-green brand, tangerine "tool tape" accent, a characterful grotesk for headings | **Chosen** |
| B. Night shift | Near-black UI with electric yellow, hazard stripes | Rejected: reads "emergency / towing", feels risky for letting someone into your home |
| C. Clean clinic | White + blue, rounded everything | Rejected: it's what every marketplace already looks like; no Egyptian warmth |

**Why A fits:** the customer is inviting a stranger into their home. Green says
calm and trust; paper and tangerine say craft and humanity. It feels local
without falling into clichés (no pyramids, no papyrus).

## Color

All text pairs meet WCAG 2.1 AA (≥ 4.5:1 body, ≥ 3:1 large text and UI shapes).

| Token | Light | Dark | Use |
|-------|-------|------|-----|
| `canvas` | `#F5F1E8` | `#0D1412` | App background (warm paper / deep enamel) |
| `surface` | `#FFFFFF` | `#151E1B` | Cards, sheets |
| `sunken` | `#ECE6DA` | `#1C2724` | Inputs, skeletons, chips |
| `line` | `#DDD5C6` | `#2A3632` | Hairlines, borders |
| `ink` | `#14211D` | `#EEF2EE` | Primary text (14.7:1 / 16.5:1) |
| `inkMuted` | `#5A6661` | `#9AA8A2` | Secondary text (5.3:1 / 6.9:1) |
| `brand` | `#0E5A47` | `#5CCBA6` | Primary actions, selected states |
| `onBrand` | `#FFFFFF` | `#06231A` | Text on brand (8.2:1 / 8.4:1) |
| `brandSoft` | `#D7EBE3` | `#173A30` | Selected chip fill, badges |
| `accent` | `#E8601C` | `#FF8F4F` | "Tool tape": ratings, live status, highlights (shapes only in light) |
| `accentInk` | `#B4470F` | `#FF8F4F` | Accent-colored text (5.5:1 / 7.5:1) |
| `accentSoft` | `#FBE3D3` | `#3A2316` | Accent backgrounds |
| `success` | `#1B6E45` | `#6FD39B` | Completed |
| `warning` | `#9A5B00` | `#F2B661` | Pending |
| `danger` | `#B3261E` | `#FF8A80` | Cancel, errors |

Banned: purple gradients, pure black `#000`, pure-white canvas, more than one
accent per screen region.

## Typography

| Role | Family | Notes |
|------|--------|-------|
| Display / headings (Latin) | **Bricolage Grotesque** (variable, `wght` 700, `opsz` 48) | Ink-trap grotesk with character; used sparingly |
| Everything else + all Arabic | **IBM Plex Sans Arabic** (400/500/600/700) | Designed as one system for Arabic and Latin, excellent legibility, true Arabic shapes, not a "Latin font with Arabic bolted on" |

Arabic headings fall back to Plex Sans Arabic Bold (Bricolage has no Arabic), so
both scripts get a real typeface. Arabic line height is +0.15 above Latin for
diacritics. Numerals stay Western in both languages (Egyptian app convention for
prices and times).

| Style | Size / line height | Weight |
|-------|--------------------|--------|
| `display` | 34 / 40 | 700 |
| `headline` | 26 / 32 | 700 |
| `title` | 20 / 26 | 600 |
| `titleSmall` | 17 / 22 | 600 |
| `body` | 15 / 22 | 400 |
| `bodyStrong` | 15 / 22 | 600 |
| `label` | 13 / 18 | 500 |
| `caption` | 12 / 16 | 500, +0.2 tracking (Latin only) |

All sizes scale with the system text-scale setting (tested to 1.6×; layouts
wrap rather than clip).

## Space, radius, elevation

- **Spacing (4-pt):** `xs 4 · sm 8 · md 12 · lg 16 · xl 24 · xxl 32 · xxxl 48`.
  Screen gutter 20, card padding 16, section gap 28.
- **Radius:** `sm 10` (chips, inputs) · `md 16` (cards) · `lg 24` (sheets, hero)
  · `pill 999`. One radius per component, never mixed in the same row.
- **Elevation:** no default Material shadows. Cards sit on the canvas with a
  1-px `line` border. Floating elements (sticky CTA, sheets) get one soft,
  tinted shadow: `0 8 24 ink@8%`. Dark mode drops shadows and lifts with a
  lighter surface instead.

## Iconography

Material Symbols *Rounded* at 22/24 dp, 2 dp optical stroke, used for UI.
Service categories get a tinted rounded-square tile (brandSoft / accentSoft
alternating). No emoji anywhere. Pros are shown with initials on a generated
two-tone tile (no stock photos of people), so demo data never looks fake.

## Logo

A rounded-square "O" whose inner counter is a **hex nut**: the osta's tool
and a home's front door in one shape, with a tangerine strip (the tool
tape) cut across the base. Wordmark set in Bricolage Grotesque Bold,
Arabic lockup in Plex Sans Arabic Bold. Files: `assets/brand/logo.svg`,
`assets/brand/icon.svg`.

## Motion

Principle: **motion shows cause and effect, never decoration.**

| Moment | Motion | Duration / curve |
|--------|--------|------------------|
| Press on any tappable card/button | Scale to 0.97 + haptic `selectionClick` | 90 ms in, 160 ms out, `easeOutCubic` |
| List entrance | 40 ms stagger, 12-dp rise + fade | 320 ms, `easeOutCubic` |
| Pro card → profile | `Hero` on the avatar tile | 360 ms, `fastOutSlowIn` |
| Page push | Shared-axis horizontal (slide 24 dp + fade), mirrored in RTL | 300 ms |
| Booking confirmed | Check draws in, ring pulses once, `heavyImpact` haptic | 700 ms |
| Status timeline | Active dot breathes (opacity 1 → .45) | 1.4 s loop |
| Skeletons | Shimmer sweep, direction follows reading order | 1.2 s loop |

**Reduced motion:** when `MediaQuery.disableAnimations` is on, all of the
above become instant cross-fades of ≤ 120 ms and loops stop.

## RTL

- Every padding uses `EdgeInsetsDirectional`; every alignment uses
  `AlignmentDirectional`.
- Directional icons (back, chevrons, arrows) flip automatically
  (`Icons.arrow_back_rounded` matches text direction); progress and shimmer run
  right-to-left in Arabic.
- Prices: `350 ج.م` in Arabic, `EGP 350` in English.

## Accessibility

- AA contrast throughout (table above).
- Minimum touch target 48 × 48 dp, including chips and stars.
- `Semantics` labels on icon-only buttons, rating stars ("Rated 4.8 out of 5"),
  status steps and the logo.
- Text scale respected; no fixed-height text containers.
- Focus order follows reading order in both directions.

## Components (lib/ui/widgets)

`OstaButton` (primary / secondary / ghost / danger, loading state) ·
`Pressable` (scale + haptic) · `OstaCard` · `SectionHeader` · `CategoryTile` ·
`ProTile` · `ProAvatar` · `RatingStars` · `StatusPill` · `StatusTimeline` ·
`DayStrip` · `SlotGrid` · `Skeleton` / `Shimmer` · `EmptyState` ·
`ErrorState` · `OstaLogo`.

© 2026 Hassan Osama Elnesr — Elevate
