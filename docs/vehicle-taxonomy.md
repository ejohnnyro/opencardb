# Vehicle taxonomy construction plan

Status: plan draft, 2026-12-26. Companions: [DATA_SOURCES.md](DATA_SOURCES.md),
[data-model.md](data-model.md). Goal: our own makes/models/generations/
variants with stable IDs, built only from lawful open data plus curation
with provenance. No proprietary vehicle tables, ever — not as keys, not as
bulk seed, not as "reference while typing".

## Sources, in build order

### 1. EEA CO2 monitoring — the backbone (2010 → today)

Every new passenger car registered in EU/NO/IS, reported per type/variant/
version: manufacturer, type-approval number, type, variant, version, make,
commercial name, engine capacity and power, fuel, mass, wheelbase.
Published annually (Regulation (EU) 2019/631), CC BY 4.0.

What it gives us: the authoritative list of what was actually sold in
Europe, with registration counts (popularity weighting for free), type-
approval numbers as lawful external IDs, and engine capacity/power/fuel
per version.

What it does not give: engine codes, body type reliably, generations/
facelifts, anything registered new before 2010, vans/trucks/motorcycles
(separate EEA datasets exist for vans; later).

### 2. RDW (Netherlands) + Traficom (Finland) — depth and history

- RDW open data (CC0): the Dutch register — make, trade name, first
  admission, fuel, dimensions, type-approval data. Aggregated by us to
  variants; plates never stored.
- Traficom open data (CC BY 4.0): anonymised Finnish register, quarterly,
  vehicles in traffic use, introduction years back decades — this is how
  pre-2010 models and surviving parc enter the taxonomy legally.

Both are fleet snapshots, not catalogues: they tell us what exists on the
road, with counts. Noise (typos, one-off imports) is filtered by count
thresholds and cross-source agreement.

### 3. Wikidata (CC0) — generations and structure

Model generations, production years, predecessor/successor, body styles,
multilingual labels. Uneven quality: used as curation input with
provenance, never blindly trusted, corrections flow back upstream where
practical.

### 4. NHTSA vPIC (free) — WMI and US makes/models

World Manufacturer Identifiers and US-market structure. Secondary for a
Europe-first project; WMI table is useful from day one.

### 5. Community curation — the gaps

Engine codes, generation boundaries, facelifts, Dacia/Renault specifics,
brake-system particularities: added by contributors with evidence
(certificate of conformity fields, manufacturer documents they own,
workshop records), each as sourced assertions. This is slow by design;
it is also the moat — curated, provenanced, correctable.

## Build pipeline

1. **Ingest raw, untouched.** Each dataset release stored as-is with a
   `sources` record (owner, licence, date, checksum). Transformations are
   code in this repo, rerunnable.
2. **Normalise makes.** Manufacturer denominations differ per country and
   year ("RENAULT", "RENAULT SAS", "DACIA"). A curated alias table maps
   them to our makes; every mapping decision is reviewed, not regexed
   into existence.
3. **Extract models.** Commercial name → model, with alias table per make.
   Trim levels and engine badges stripped by curated rules per make.
4. **Derive variants.** Group type/variant/version + capacity/power/fuel
   into candidate variants; registration counts kept as popularity.
   Candidate ≠ published: variants enter the public taxonomy after
   validation rules pass (count threshold or cross-source confirmation).
5. **Attach generations.** Wikidata + curation; variants without a known
   generation attach to the model directly (schema allows it) and get
   generation later. Never guess a generation boundary.
6. **Enrich particularities.** Brake systems, disc diameters, option codes
   arrive with fitment data from brands/workshops, as variant attributes
   with provenance — not from the vehicle sources above.
7. **Publish with IDs.** Once published, an ID never changes meaning.
   Duplicates merge with redirect (`entity_merges`). Splits create new
   IDs; the old ID keeps resolving with an explanation.

## ID and slug policy (proposal)

- Public ID: plain integer per entity type in API/dumps, prefixed form
  (`ocdb:variant:12345`) accepted everywhere an ID is taken. Decision
  pending.
- Slugs: human-readable, unique within parent, stable; slug changes keep
  redirects. Slugs are labels, not identity.

## Coverage targets (honest)

- Phase 1 (MVP): passenger cars sold in Europe 2010+, top models by parc
  in RO + EU. Filters category fitment on top.
- Phase 2: pre-2010 survivors via Traficom/RDW + curation; light vans.
- Later: trucks, motorcycles, US market depth. Each needs its own source
  review before ingest.

## Quality gates

- No variant published from a single noisy register row.
- Make/model alias mappings reviewed by a human before first publish,
  then regression-tested on each new release.
- Every published entity traceable to source records; an entity with no
  provenance is a bug, not a shortcut.
- Quarterly refresh cadence aligned with Traficom; EEA annual; RDW as
  needed. Diffs reviewed before publish, never auto-published.

## Open questions

1. EEA licence wording per release — confirm CC BY 4.0 on the exact
   datasets we ingest, record in `sources`.
2. Other EU open registers beyond NL/FI worth adding (check per country;
   several publish aggregates only).
3. Romanian parc data (RAR/DRPCIV statistics) for local popularity
   weighting — availability and licence to verify.
4. Engine-code source strategy: curation only, or manufacturer documents
   under agreement per make?
