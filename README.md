# OpenCarDB

**An open, free database of automotive parts fitment — which part fits which vehicle — built in the open, for everyone.**

> Status: early design phase. No public database yet. This repository holds the schema, tools, taxonomy, rules and manifest. The database itself will live in PostgreSQL, with public dumps and an API.

## The problem

Knowing which spare part fits which car is basic infrastructure for the entire independent aftermarket: small shops, workshops, distributors, and drivers themselves. Today that knowledge is centralized in proprietary catalogues. Listing a brand in the dominant catalogue costs an entry fee plus annual fees scaled to sales, with a minimum equivalent to millions of euros in turnover. Small brands, own-label brands and regional manufacturers are effectively locked out — and small shops pay licence fees just to answer "does this fit my car?".

The data exists. Manufacturers know what they make. Shops know what they sell and fit. Workshops know what actually works. What is missing is an open place to put it together.

## The idea

OpenCarDB applies the OpenStreetMap / Open Food Facts model to parts fitment:

- **Open data.** The database is published under the Open Database License (ODbL). Anyone can download it, self-host it, and build on it — forever. The data can never be locked away later.
- **Open code.** The API, importers and shop plugins are MIT-licensed.
- **Distribution first.** We don't build a database and wait for the world. We ship a free WooCommerce vehicle-selector plugin for small shops; their catalogues and corrections feed the database.
- **Brands claim, not pay.** Parts appear first through shops and community contributions, often incomplete. Brands claim their profile for free, correct and complete their own data, and get public pages, quality reports and easy import tools in return.
- **Fitment is an assertion, not a fact.** Every part↔vehicle link carries provenance: who asserted it, from what source, with what confidence, and its correction history.

## How it will be funded

The data and code stay free. What can be sold is convenience: a hosted API with uptime guarantees, support, assisted onboarding for brands, and analytics. Self-hosting remains free and unlimited. We sell the service, never the data.

## What OpenCarDB is not

- Not a copy of any proprietary catalogue. Data scraped or derived from TecDoc, Autodoc, distributor webshops or any source whose terms forbid reuse is **not accepted**. See [DATA_POLICY.md](DATA_POLICY.md).
- Not affiliated with TecAlliance or TecDoc. TecDoc is a trademark of its owner; it is mentioned here only to describe the category of proprietary fitment catalogues this project is an open alternative to.
- Not a shop. OpenCarDB holds fitment knowledge, not prices or stock.

## Roadmap in one line

Narrow first: one part category (filters), common European vehicles, end to end — schema, vehicle taxonomy, import, API, public pages, WooCommerce plugin. Then grow category by category, country by country. See [ROADMAP.md](ROADMAP.md).

## Repository layout

| Path | What lives there |
|---|---|
| `schema/` | Database schema (PostgreSQL) and migrations |
| `taxonomy/` | Vehicle taxonomy and part-type taxonomy, with stable own IDs |
| `importers/` | CSV/Excel/API importers for brands and shops |
| `api/` | Public API server (self-hostable) |
| `web/` | Public pages per part/vehicle (SEO + AI-readable) |
| `plugins/woocommerce/` | Free vehicle-selector plugin for WooCommerce shops |
| `docs/` | Architecture and data-model documentation |
| `examples/` | Example import files |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [GOVERNANCE.md](GOVERNANCE.md). The short version: contribute only data you have the right to share, always with provenance.

## Licenses

- Data: [ODbL 1.0](LICENSE-DATA.md) (proposed — see file)
- Code: [MIT](LICENSE-CODE)
