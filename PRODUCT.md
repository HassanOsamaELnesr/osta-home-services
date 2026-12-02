# Osta — Product brief

> **Osta (أسطى)** — book a vetted plumber, electrician or cleaner in two taps, see
> the price before they arrive, and follow the visit live.

## Target customer

1. **Households in Greater Cairo, Alexandria and the new cities** (New Cairo,
   Sheikh Zayed, 6th of October): 25–45, smartphone-first, Arabic or English,
   tired of asking the building's bawab for "someone who knows someone".
2. **Independent tradespeople (the *osta*)**: plumbers, electricians, AC
   technicians, carpenters, painters and cleaning crews who live on word of mouth
   and lose days between jobs.
3. Second wave: property managers and compound admins who book on behalf of many
   units.

## The problem

- Finding a trustworthy tradesperson is still done through WhatsApp groups and
  phone numbers on stickers. Nobody knows the price until the job is done.
- No-shows and "I'll be there in 10 minutes" (two hours later) are the norm.
- Good tradespeople have no portable reputation; bad ones face no consequence.

## The solution (MVP)

| # | Feature | Status in v1.0 |
|---|---------|----------------|
| 1 | Bilingual onboarding (Arabic RTL / English) and email sign-in | ✅ |
| 2 | Six service categories with search | ✅ |
| 3 | Pro listings: rating, jobs done, distance, hourly rate, availability filter | ✅ |
| 4 | Pro profile: verified badges, services with fixed starting prices, reviews | ✅ |
| 5 | Booking flow: service → day → time slot → address → notes → upfront estimate | ✅ |
| 6 | Booking tracker with a five-step status timeline | ✅ |
| 7 | Cancel a booking, rate a finished job (stars + tags + comment) | ✅ |
| 8 | Saved addresses, language and theme settings | ✅ |
| 9 | Demo mode with seeded data (no backend needed) | ✅ |
| 10 | Firebase mode: Auth, Firestore, Cloud Messaging push for status changes | ✅ (needs your project) |

Out of scope for v1 (roadmap): pro-side app, in-app payments (Paymob / Fawry),
chat, live map tracking, warranty claims, B2B compound accounts.

## Pricing

Customers book for free. Revenue comes from a small service fee per booking and
from subscriptions.

| Plan | Who | Price (EGP / USD) | What you get |
|------|-----|-------------------|--------------|
| **Free** | Customers | 0 | Booking, tracking, ratings. 15 EGP service fee per booking |
| **Osta Plus** | Customers | 79 EGP / $1.99 per month · 790 EGP / $19 per year | No service fee, priority slots, 30-day job warranty |
| **Starter** | Pros | 0 | Listed, 15% commission per job |
| **Pro** | Pros | 299 EGP / $6 per month | 8% commission, "Top pro" placement, verified badge fast-track |
| **Crew** | Teams up to 5 | 899 EGP / $18 per month | 5% commission, team calendar, shared reviews |

White-label licence for property developers and compounds: from 25,000 EGP /
$500 one-time setup + 2,500 EGP / $50 per month.

## Why someone pays

- **Households** pay for certainty: a fixed starting price, a confirmed time and
  someone accountable. One avoided bad job is worth a year of Osta Plus.
- **Pros** pay because a full calendar beats a 15% commission, and their rating
  becomes an asset they own.
- **Developers and compounds** pay to offer residents a branded maintenance app
  without building one.

© 2026 Hassan Osama Elnesr — Elevate
