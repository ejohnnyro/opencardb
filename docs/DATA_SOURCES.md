# Legal data sources, by category (draft)

Status: research draft, 2026-12-26. Every source below must be re-verified
(terms, licence, coverage) before first import. This document is the working
map for where OpenCarDB data may legally come from. It complements
[DATA_POLICY.md](../DATA_POLICY.md): policy says what is accepted, this file
says where it concretely comes from.

Verdicts: **USE** = open licence, import with attribution as required.
**ASK** = usable only with the owner's written permission / agreement.
**REFERENCE** = may be consulted to verify individual facts, never bulk-copied.
**NEVER** = do not ingest.

## Legal frame (why this file exists)

- **EU database right (Directive 96/9/EC, Art. 7):** the maker of a database
  who made a substantial investment can prevent extraction/re-utilisation of
  the whole or a substantial part, and repeated systematic extraction of
  insubstantial parts that conflicts with normal exploitation. Individual
  facts are not owned; a systematically copied catalogue is actionable even
  if every row is "just a fact".
- **Contract terms** bind independently of database right. A public web
  catalogue is public to *look at*, not to harvest.
- **Trademarks:** brand/model names are used nominatively, to identify parts
  and vehicles. No affiliation or endorsement is implied.
- **Access ≠ republication:** EU Regulation 2018/858 gives independent
  operators access to repair/maintenance information and OE parts data
  (Art. 61, Annex X), possibly for a reasonable fee (Art. 63) — but
  duplicating/republishing that information requires negotiating with the
  manufacturer. Access rights help us verify and negotiate; they do not
  seed the open database by themselves.

## 1. Vehicle taxonomy (make / model / generation / variant / engine)

| Source | What it gives | Terms | Verdict |
|---|---|---|---|
| EEA CO2 monitoring of new passenger cars (Reg. (EU) 2019/631) | Every new car registered in EU/NO/IS since 2010: manufacturer, type-approval no., type/variant/version, make & commercial name, engine capacity/power, fuel, mass, wheelbase | EEA reuse policy / CC BY 4.0 (verify per dataset) | **USE** — backbone for EU makes/models/variants + registration counts as popularity signal |
| RDW open data (Netherlands vehicle register) | Technical data per registered vehicle: make, model, body, fuel, power, displacement, dimensions, first admission | CC0 | **USE** — aggregate to variants; never publish plates |
| Traficom open vehicle data (Finland) | Anonymised register extract: class, make, trade name, fuel, power, engine size, mass, dimensions, year | CC BY 4.0 | **USE** |
| Wikidata | Model catalogue facts: manufacturer, production years, body type, labels in many languages | CC0 (structured data; images separate) | **USE** — generations, years, multilingual names; verify, coverage uneven |
| NHTSA vPIC (USA) | Makes/models sold in US, VIN structure, WMI codes, standalone DB download | US government public data, free API | **USE** — US-market supplement, WMI/manufacturer identity |
| National type-approval / registration statistics (KBA, ACEA, national stats) | Model-level registrations, type-approval variants | Varies; often attribution reuse | **USE/ASK** per source |
| VehiclesDB and similar open compilations | Reconciled make/model lists from official registers | CC BY 4.0 (claimed) | **VERIFY** provenance before use; prefer primary sources |
| Proprietary vehicle tables (TecDoc K-types, VCdb) | Vehicle taxonomy with proprietary IDs | Subscription licence | **NEVER** as keys or bulk source; our IDs are our own |

Gaps to close by community curation: generations/facelifts, engine codes,
body variants for older EU models (pre-2010), Romanian-market specifics
(Dacia/Renault variants). These are facts we record from public sources and
contributor knowledge, with provenance.

## 2. Part types and criteria (taxonomy of parts)

| Source | What it gives | Terms | Verdict |
|---|---|---|---|
| Our own taxonomy | Part-type tree + criteria per type (dimensions, position, fitting notes) | Ours | **USE** — designed from domain knowledge |
| ETIM classification model (English master) | Technical product classes/features/units | Open Data Commons Attribution | **REFERENCE/USE** for criteria design where automotive classes exist; ETIM does not model vehicles/fitment |
| ACES/PIES reference data (PCdb, PAdb, VCdb, Qdb) | Part types, attributes, vehicle configs, qualifiers | Paid subscription | **NEVER** bulk; standard *formats* may be supported for import/export |
| TecDoc generic articles / criteria | Part types and criteria system | Proprietary | **NEVER** copy; design our own equivalents |

## 3. Parts (brand, article number, attributes, EAN)

| Source | What it gives | Terms | Verdict |
|---|---|---|---|
| Brand data feed (direct agreement) | The brand's own catalogue: article numbers, attributes, EAN, OE cross-refs, fitment | Agreement + contributor terms (ODbL) | **ASK → USE** — primary intended source |
| Manufacturer PDF catalogues | Applications, specifications, cross-references | Copyright; reuse needs permission | **ASK** — small/mid brands often agree; never scrape-harvest without it |
| Manufacturer public online catalogues (MANN-FILTER, febi partsfinder, MAHLE, Schaeffler, …) | Searchable fitment/specs per part | Website terms | **REFERENCE** — verify individual facts; no bulk extraction |
| Shop catalogues | Products a shop sells, its own descriptions/photos | Shop's rights; underlying fitment may be licensed from elsewhere | **ASK** — only what the shop itself has rights to share; provenance declaration required |
| GS1 / EAN registries | GTIN identity | Restricted lookup terms | **REFERENCE** — store EANs supplied by brands/shops; do not bulk-harvest registries |
| Community contributions | Part existence, photos, measurements | Contributor terms | **USE** with review |

## 4. Fitment assertions (part ↔ vehicle) — the core

| Source | What it gives | Terms | Verdict |
|---|---|---|---|
| Brand feed / brand-claimed profile | Manufacturer-confirmed applications | Agreement (ODbL) | **ASK → USE** — highest confidence |
| Shop/workshop real-world evidence | Fitted successfully, returns for wrong fitment, order history patterns | Contributor terms | **USE** with review — confidence by evidence |
| Community reports | "This fits / does not fit my car" + evidence (photo, OE no.) | Contributor terms | **USE** with review |
| Derived from OE cross-reference | Part replaces OE X; OE X fits vehicle V (from a lawful source) ⇒ probable fitment | Depends on both inputs | **USE** as *probable*, never silently upgraded to confirmed |
| Derived from dimensions/specs | e.g. filter thread + dimensions match application requirements | Our analysis | **USE** as *probable* with method recorded |
| OE parts data via Reg. 2018/858 access | OE number, naming, validity, fitting attributes per VIN | Access for a fee; republication needs manufacturer agreement | **ASK** — negotiate; do not republish on access alone |
| TecDoc / Autodoc / distributor webshops | Complete fitment | Proprietary / terms | **NEVER** — no copying, no laundering via intermediaries |

## 5. OE and equivalent cross-references

| Source | Terms | Verdict |
|---|---|---|
| Brand catalogues/feeds (their own cross-refs) | Agreement | **ASK → USE** |
| Manufacturer PDF cross-reference lists | Permission | **ASK** |
| Community/workshop knowledge | Contributor terms | **USE** with review |
| Proprietary interchange databases | Subscription | **NEVER** bulk |

## 6. Images and documents

| Source | Terms | Verdict |
|---|---|---|
| Brand-supplied product photos | Agreement | **ASK → USE** |
| Shop/contributor photos | Contributor terms | **USE** |
| Wikimedia Commons | Per-file CC licences | **USE** with per-file attribution |
| Manufacturer website images | Copyright | **REFERENCE** only without permission |

## 7. Explicitly out of scope

Prices, stock, supplier identities and commercial terms are not OpenCarDB
data. Personal data (owners, plates, VINs of individuals) is never stored;
register datasets are aggregated to variants before use.

## Provenance record (every import, no exceptions)

For each batch: source, owner, licence/agreement reference, date obtained,
who obtained it, transformation applied, and the contributor's declaration
of right to share. Assertions keep source type, contributor, confidence and
history (see data-model.md). A batch without a provenance record does not
enter the public database.

## Verification checklist before first import from any source

- [ ] Licence/terms read in full, archived with date.
- [ ] Redistribution under ODbL explicitly permitted (not just "free to use").
- [ ] Attribution requirements captured.
- [ ] Personal data excluded/aggregated.
- [ ] Sample checked for accuracy against a second source.

## Open questions

1. EEA dataset licence wording per release (CC BY 4.0 vs EEA reuse policy) —
   confirm on the dataset page before import.
2. Whether any EU member state publishes a full open vehicle register
   beyond NL/FI (survey DE/FR/ES/IT/PL/RO).
3. Romanian sources: RAR/DRPCIV public statistics for parc composition
   (popularity weighting for RO-first coverage).
4. Legal review of contributor terms + ODbL choice before first brand feed.
