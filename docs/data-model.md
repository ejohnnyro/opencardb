# Data model (v1 draft)

Status: design draft, 2026-12-26. Companion: [DATA_SOURCES.md](DATA_SOURCES.md)
(where data may come from), [../schema/0001_init.sql](../schema/0001_init.sql)
(the executable form of this document), [../DATA_POLICY.md](../DATA_POLICY.md).

## Principles

1. **Assertions, not facts.** A fitment link is a claim: who asserts it, from
   what source, with what confidence, since when, and what replaced it.
   Conflicting claims coexist until evidence resolves them.
2. **Own stable IDs.** Every entity gets an OpenCarDB ID that is never reused
   and never changes meaning. Merged entities redirect to the survivor;
   nothing disappears silently. External identifiers (Wikidata QID,
   type-approval number, WMI) are attributes, stored only where lawful —
   never proprietary catalogue keys.
3. **Provenance or it doesn't exist.** Every imported batch has a `sources`
   record (owner, licence/agreement, date, declaration of right to share).
   Every assertion points at a source and a contributor.
4. **Missing stays missing.** Unknown fields are NULL. Uncertain claims are
   marked probable/disputed. Nothing is guessed into existence.
5. **No commercial or personal data.** No prices, stock, suppliers, owners,
   plates or individual VINs. Register data is aggregated to variants.

## Entities

### Vehicles

- `vehicle_makes` — make (brand of vehicle), slug, country, WMI prefixes.
- `vehicle_models` — model under a make (e.g. Logan), slug.
- `vehicle_generations` — generation/facelift of a model, production years,
  body types offered. Optional level: variants may attach to a model
  directly when generation is unknown.
- `vehicle_variants` — the fitment target: model (+generation), body type,
  engine code, fuel, displacement, power, transmission, drive, production
  years. This is the level parts fit or don't fit.
- `variant_attributes` — particularities of a variant that year/make/model
  (YMM) cannot express. Real cars ship with 2–3 brake systems, disc
  diameters, caliper manufacturers, suspensions or option packages inside
  the same YMM and even the same engine. Attributes are claims with
  provenance, like everything else: `brake_system`, `brake_disc_diameter_mm`,
  `caliper_manufacturer`, `suspension_type`, `steering_type`, `market`,
  `production_plant`, option/PR codes, etc. Definitions live in
  `variant_attribute_definitions` so codes stay controlled, not free text.
- `fitment_qualifiers` — conditions on an assertion: this disc fits
  *only with* brake system X, *from* chassis number Y, *excluding* option
  Z, *for* market W. A qualifier narrows an assertion; it never widens it.
  YMM + variant attributes + qualifiers together are the real fitment
  statement. Any UI that shows "fits your car" from YMM alone is lying
  whenever particularities exist, so the API must surface qualifiers and
  ask for the particularity when it matters.
- `entity_names` — multilingual names and aliases for makes/models/
  generations/part types (lang, name, kind: primary/alias).
- `entity_external_ids` — lawful external identifiers per entity
  (wikidata, type_approval, wmi, eea_type_variant_version, …).

### Parts

- `brands` — parts brand; claimable by its owner (`claimed_by`), claim
  status. A claimed brand controls its own profile, not others' assertions.
- `part_types` — own taxonomy tree (parent_id), slug. Designed by us;
  criteria design may reference ETIM (attribution) but the tree is ours.
- `criteria` — attribute definitions per part type or global: code, label,
  data type (number/text/boolean/enum), unit, allowed values.
  Example oil-filter criteria: thread, height_mm, outer_diameter_mm,
  bypass_valve_bar, anti_drainback_valve.
- `parts` — brand + article number (raw and normalized for search:
  uppercase, separators stripped), part type, EAN (optional, GS1-checked),
  status (active/discontinued), superseded_by for replaced numbers.
- `part_criteria_values` — typed criterion values per part, each with its
  own source (a dimension from the brand feed and one measured by a
  workshop are two claims, not one overwritten field).

### Assertions

- `fitment_assertions` — part ↔ vehicle variant, with:
  - `polarity`: `fits` / `does_not_fit` (negative knowledge is data:
    "this filter does NOT fit the facelift" prevents returns),
  - `confidence`: `confirmed` / `probable` / `disputed`,
  - `source_id`, `contributor_id`, `evidence` (free text / reference),
  - `fitting_notes`, `position` (front/rear/left/right where relevant),
  - `status`: `active` / `superseded` / `rejected` / `hidden`,
  - `supersedes_id` — correction chain; history is never rewritten.
- `oe_references` — part ↔ OE number assertions, same provenance pattern.
- `part_equivalences` — part ↔ part equivalence assertions, confidence
  distinguishes confirmed equivalent from probable.
- `assertion_reviews` — steward review decisions on assertions.

### People and provenance

- `contributors` — person / shop / brand / workshop / system; display name;
  reputation derived from accepted corrections (computed, not stored).
- `sources` — one record per import batch or agreement: source type
  (brand_feed, manufacturer_catalogue, public_dataset, shop, workshop,
  community, derived), owner, licence/agreement reference, obtained date,
  declaration of right to share, transformation notes.
- `entity_merges` — duplicate resolution: merged entity → survivor, reason,
  who/when. Public IDs of merged entities redirect forever.

## Confidence and conflict rules

- `confirmed` requires manufacturer data, or workshop/shop evidence from
  real fitting, or two independent probable sources agreeing.
- Derived claims (OE cross-reference chain, dimension matching) start as
  `probable`, with the derivation recorded in `evidence`.
- A `confirmed` `does_not_fit` overrides `probable` `fits` for display;
  both remain stored.
- Active assertions that disagree (fits vs does_not_fit at same or higher
  confidence) mark the pair `disputed` in summary views until a steward
  review supersedes one side.
- Brand-claimed corrections carry the highest weight for that brand's own
  parts, but do not delete community assertions; they supersede them with
  the chain visible.

## Views (read model)

- `current_fitment` — active fitment assertions only.
- `fitment_summary` — per (part, variant): best polarity/confidence,
  assertion count, conflict flag. This is what API/plugin display, with
  confidence shown honestly.
- `part_search` — normalized article number + EAN + brand for lookup.

## What is deliberately not modelled yet

- VIN decoding (later; needs its own legal/technical design).
- Prices/stock/suppliers (never — out of scope by policy).
- Repair instructions, torque values, labour times (RMI territory;
  possible later under its own source agreements).
- Tyres/oils approval specs as fitment (different assertion shape;
  category design when we get there).

## Open design questions

1. ~~Variant granularity~~ — decided 2026-12-26: YMM is not enough.
   Particularities (brake system, disc diameter, caliper manufacturer, …)
   are first-class: `variant_attributes` + `fitment_qualifiers` from v1.
   Open sub-question: the initial controlled list of attribute/qualifier
   codes, to be grown category by category (brakes first).
2. Public ID format: plain integer vs prefixed (`ocdb:part:12345`) in API
   and dumps.
3. Criteria value conflicts: display rule when brand and workshop
   measurements differ (show both? prefer brand?).
4. Multilingual part-type names: EN master + RO/DE first, community later.
