# Brand import format (v1 draft)

Status: design draft, 2026-12-26. Examples:
[../examples/brand-import/](../examples/brand-import/).

Design goal: a small brand with a spreadsheet and no IT department can
send us its catalogue in an afternoon. If the format needs a consultant,
we failed. Everything a brand already produces for other catalogues can
be mapped by our importer; the brand never reformats by hand twice.

## The package

One ZIP (or one Excel workbook with the same sheets), UTF-8 CSVs:

| File | Required | Contents |
|---|---|---|
| `parts.csv` | yes | one row per article |
| `fitment.csv` | yes | one row per part ↔ vehicle assertion |
| `oe-references.csv` | no | OE numbers per article |
| `equivalences.csv` | no | equivalent articles of other brands |
| `manifest.txt` | yes | brand, contact, format version, declaration |

The manifest carries the contributor declaration in plain language:
*"We own this data or have the right to share it, and we license it to
OpenCarDB under the contributor terms (ODbL)."* No declaration, no import
— enforced by the importer, recorded in `sources`.

## parts.csv

Columns: `article_number` (required), `part_type` (our slug, e.g.
`oil-filter`; unknown types are reported, never guessed), `ean`
(optional, GS1-checked), `status` (`active`/`discontinued`),
`superseded_by` (article number), then criteria as `crit_<code>` columns
matching the part-type definition (`crit_thread`, `crit_height_mm`, …).

- Article numbers are kept exactly as printed; normalisation for search
  is our job, not the brand's.
- Missing required criteria: the part imports as **incomplete**, gaps
  visible in the validation report and quality report. We never invent
  values, and we never silently drop rows.
- Unknown `crit_` columns are reported back with suggestions, not ignored.

## fitment.csv

One row per assertion: `article_number`, vehicle identification,
`polarity` (`fits`/`does_not_fit`, default `fits`), `position`,
`fitting_notes`, qualifier columns.

Vehicle identification, human-first — brands write what they know:

`make`, `model`, `generation` (optional), `engine_code` (optional),
`fuel`, `power_kw`, `displacement_cc`, `body_type`, `year_from`,
`year_to`.

Our matcher resolves rows to variants and reports three buckets:
**matched** (one variant), **ambiguous** (several variants — brand picks
or narrows with engine/years/qualifiers), **unmatched** (vehicle unknown
to taxonomy — queued for taxonomy curation, assertion held, not lost).
Ambiguity is shown, never resolved by guessing.

Qualifier columns mirror the schema: `qual_brake_system`,
`qual_chassis_from`, `qual_chassis_to`, `qual_production_from`,
`qual_production_to`, `qual_option_code`, `qual_excludes_option`,
`qual_market`. A row that fits only one brake system says so; YMM alone
is accepted but flagged when the variant is known to have
particularities that matter for that part type.

Negative fitment is welcome and valuable: `does_not_fit` rows prevent
returns and are displayed as such.

## Validation report (the product brands actually feel)

Every import is a dry run first. The brand gets a report before anything
publishes:

- **Errors** (row rejected, with row number and plain-language reason):
  missing article number, unknown part type, invalid EAN check digit,
  duplicate article with conflicting data.
- **Warnings** (imported, needs attention): missing required criteria,
  ambiguous vehicle match, YMM-only fitment on a particularity-sensitive
  variant, superseded article still marked active.
- **Info**: matched/unmatched counts, new vehicles queued for taxonomy,
  coverage summary per part type.
- **Diff preview**: what changes vs the brand's previous import — new,
  changed, removed articles and assertions. Removals supersede, never
  erase history.
- The report comes back as a readable page plus a CSV with one row per
  problem, so the brand can fix its source file and re-send. Re-import
  is idempotent: sending the same file twice changes nothing.

## Trust and confidence

Brand-imported assertions enter as `confirmed` for that brand's own
parts, with the import batch as source. Community/workshop assertions
coexist; conflicts surface in summary views and the brand's quality
report instead of being overwritten. A brand can correct its data any
time with a new import; corrections supersede with visible history.

## Other intake routes (same validation core)

- Excel workbook with identical sheets (for brands that live in Excel).
- API push for brands with PIM systems (later).
- Assisted import: brand sends whatever it has (PDF catalogue, existing
  export for another catalogue — its own data), we map it together,
  brand approves the mapped result before publish. The approval and
  declaration are recorded exactly like a self-service import.

## Open questions

1. Vehicle matching tolerance: exact engine code required for
   `confirmed`, or power+displacement+fuel enough when unique?
2. Image intake: URLs vs files in ZIP, licence confirmation per image.
3. Multilingual fitting notes: brand language stored as-is + translation
   workflow later?
