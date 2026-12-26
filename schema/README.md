# Schema

PostgreSQL 15+ schema for OpenCarDB. Design: [../docs/data-model.md](../docs/data-model.md).

- `0001_init.sql` — v1: contributors, sources (provenance), vehicle taxonomy
  (makes/models/generations/variants) plus variant particularities
  (`variant_attributes`: brake system, disc diameter, caliper manufacturer…)
  and assertion conditions (`fitment_qualifiers`: only-with/from-chassis/
  excluding-option), multilingual names, external IDs,
  brands, part types, criteria + typed values, parts, fitment/OE/equivalence
  assertions with polarity, confidence, status and supersede chains,
  assertion reviews, entity merges, and read views (`current_fitment`,
  `fitment_summary`, `part_search`).
- `../examples/seed.example.sql` — fictional seed demonstrating provenance,
  confirmed vs probable claims, negative fitment and conflict flagging.

Verified 2026-12-26: base schema + seed executed cleanly on PostgreSQL 16
(`fitment_summary` reported the seeded conflict, `has_conflict = true`);
the particularities extension (`variant_attributes`, `fitment_qualifiers`,
brake-disc seed) validated with the PostgreSQL parser (pglast), full
re-execution pending.

Draft only; expect breaking changes until the first public dump.
