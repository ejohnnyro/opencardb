# Architecture (draft)

The repository is not the database. Git holds schema, tools, taxonomy,
rules and decisions. The data lives in PostgreSQL; the public gets dumps
and an API.

```
brands ──CSV/API──┐
shops ───plugin───┼──► import + validation ──► PostgreSQL ──► public API
community ────────┘     (provenance,           (assertions,    ├─► dumps (ODbL)
                         confidence,            history)       ├─► web pages
                         review queue)                         └─► WooCommerce plugin
```

Principles:

- **Assertions, not facts.** A fitment link is a claim with source,
  confidence and history. Conflicting assertions can coexist until resolved.
- **Own stable IDs.** Vehicles, part types and parts get OpenCarDB IDs that
  never change meaning. External identifiers are attributes, not keys.
- **Self-hostable everything.** API, importers and plugin are MIT; the dump
  is ODbL. The hosted service sells convenience, not access.
- **Boring technology.** PostgreSQL, plain CSV import, REST/JSON API,
  server-rendered public pages. Zero-budget friendly.
