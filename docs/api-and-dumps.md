# Public API and open dumps

Status: design draft, 2026-12-26. OpenAPI sketch:
[../api/openapi.yaml](../api/openapi.yaml). Companions:
[data-model.md](data-model.md), [import-format.md](import-format.md).

## Principle

The data is open; the service is the business. Anyone can download the
full dump and self-host, free and unlimited, forever. The hosted API
sells convenience: uptime, speed, support, no infrastructure. Nobody
pays for permission to use the data — that is the whole point, and the
difference from the incumbent model.

## Access tiers (hosted API)

| Tier | Who | Limits (proposal) | Price |
|---|---|---|---|
| Anonymous | anyone, evaluation | low rate limit, no key | free |
| Free key | shops, workshops, hobbyists | generous daily quota | free |
| Paid | businesses at volume | high quota, SLA, support | subscription |
| Self-hosted | anyone | none — your hardware | free, forever |

Exact quotas are an operational decision later; the shape is fixed now so
nobody builds on a promise we retract. Free tier must be genuinely
usable by a small shop — that is the distribution engine, not a teaser.

## API shape

REST + JSON, versioned (`/v1/`), OpenAPI-described, predictable URLs.
Read-only for the public; writes go through import/contribution flows
with provenance, never anonymous mutation.

Core endpoints:

- `GET /v1/makes`, `/v1/makes/{id}/models`,
  `/v1/models/{id}/generations`, `/v1/models/{id}/variants`
- `GET /v1/variants/{id}` — variant with attributes (particularities)
- `GET /v1/parts?article_number=EX1001` — normalised lookup
  (separators/case ignored), also `?ean=`, `?brand=&part_type=`
- `GET /v1/parts/{id}` — part, criteria values with sources, status,
  supersession, OE references, equivalences
- `GET /v1/parts/{id}/fitment` — assertions with polarity, confidence,
  qualifiers, provenance summary
- `GET /v1/variants/{id}/parts?part_type=oil-filter` — the shop question:
  "what fits this car", grouped by confidence, qualifiers explicit
- `GET /v1/search?q=` — makes/models/parts free-text
- `GET /v1/part-types`, `/v1/part-types/{slug}` — taxonomy + criteria

## Honesty rules in responses

These are product rules, not implementation details:

1. **Confidence is always shown.** A probable fit is labelled probable.
   No endpoint returns a bare boolean "fits" without confidence,
   polarity and qualifiers.
2. **Qualifiers travel with the assertion.** If a disc fits only with
   brake system A, every response containing that assertion contains the
   qualifier. Clients that ignore qualifiers do so visibly.
3. **Conflicts are data.** When assertions disagree, the response says
   `has_conflict: true` and includes both sides. We never silently pick
   a winner.
4. **Provenance is summarised, not hidden:** source type (brand feed /
   workshop / community / derived), contributor kind, date. Full source
   records available per assertion.
5. **Merged IDs redirect** (301-style in API: `merged_into`), never 404
   into the void. IDs are stable forever.
6. **Incomplete is visible:** parts missing required criteria carry
   `incomplete: [criterion codes]`.

## Open dumps

- **Full dump, weekly:** PostgreSQL dump + CSV/JSONL per table, with
  schema version, licence file (ODbL, pending legal confirmation),
  source attributions, checksums, and a changelog diff vs previous dump.
- **Taxonomy-only dump:** makes/models/generations/variants + part
  types/criteria, small enough for anyone to mirror.
- **Diffs between dumps** so self-hosters can sync incrementally.
- Dumps are the guarantee behind "open": even if the hosted service
  disappeared, the data survives in every mirror. This is stated
  publicly and kept boringly true.

## Self-hosting

One container/compose file: PostgreSQL + API service + dump importer.
A shop or brand can run the whole stack on a small VPS. Documentation
treats self-hosters as first-class users, not as lost revenue — they are
the proof the model is honest, and many will still pay for hosting.

## AI / machine consumers

First-class, not an afterthought: stable IDs, structured confidence and
qualifiers, bulk dumps, permissive rate limits for research, and an
`llms.txt`-style guide to the API. An assistant answering "which oil
filter fits my Logan" should cite confidence and particularities, not
hallucinate a part number.

## Abuse and fairness

Rate limits per key/IP, no scraping needed because dumps exist.
Attribution required by licence; enforcement is social first, legal
last. No tracking of end customers: the API sees shops' queries, not
drivers' identities; no plates, no VINs, no personal data by design.

## Open questions

1. GraphQL alongside REST, or REST only for v1? (Proposal: REST only;
   dumps cover bulk/analytic needs.)
2. Webhooks/change feed for paid tier (brand data changed → notify)?
3. Signed dumps (checksum + signature) from day one?
4. Public ID format final decision (integer vs `ocdb:part:123`) — API
   accepts both in this draft.
