# API

Public read API over the OpenCarDB database. Self-hostable (MIT), with a
hosted instance offering a free tier with limits and paid tiers for
volume/uptime/support.

Planned endpoints (draft):

- `GET /v1/vehicles?make=&model=&year=` — vehicle taxonomy lookup
- `GET /v1/parts?brand=&article_number=` — part lookup
- `GET /v1/fitment?part_id=` / `?vehicle_variant_id=` — assertions with
  provenance and confidence
- `GET /v1/cross-references?oe=` — OE/AM cross-references
- `GET /v1/dump` — full database dump (ODbL)

TODO: choose stack (boring, zero-budget friendly), OpenAPI spec, rate limits.
