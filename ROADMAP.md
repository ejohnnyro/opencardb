# Roadmap (draft)

## Phase 0 — Manifest (now)

- [ ] Public repository with manifest, licenses, data policy.
- [ ] Reserve the project name (GitHub organization) and domain.
- [ ] Talk to 5–10 small shops and small/own-label brands; validate pain.

## Phase 1 — Vertical slice

One category (filters), common European vehicles, end to end:

- [ ] Vehicle taxonomy v1 (make/model/generation/engine/years/body), own IDs,
      seeded from public data with attribution.
- [ ] Part-type taxonomy for filters + criteria (dimensions, position, notes).
- [ ] Schema: parts, vehicles, fitment assertions with provenance/confidence,
      OE/AM cross-references.
- [ ] CSV import for shops/brands with validation report.
- [ ] Read-only public API + downloadable dump.
- [ ] Public pages per part and per vehicle (structured data, AI-readable).
- [ ] WooCommerce plugin: vehicle selector + fitment check on product pages.
- [ ] First 100 parts verified manually with full provenance.

## Phase 2 — Distribution

- [ ] Brand claiming flow ("claim your brand", free).
- [ ] Shop onboarding: catalogue import feeds assertions (only data the shop
      has rights to share — see DATA_POLICY.md).
- [ ] Correction reporting from orders/returns.
- [ ] Hosted API free tier with limits; paid tier for volume/uptime/support.

## Phase 3 — Growth

- [ ] More categories (brakes next), more countries/languages.
- [ ] Data stewards per category; quality reports for brands.
- [ ] Funding: founding shops, grants (e.g. NLnet), sponsors, brand services.
- [ ] Nonprofit/foundation home for the data.

## Explicitly not in the MVP

- VIN decoding, all categories, all countries, mobile app, prices/stock.
