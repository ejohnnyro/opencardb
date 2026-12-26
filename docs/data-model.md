# Data model (draft)

Core entities:

- **Vehicle make / model / generation / variant** — own taxonomy:
  make, model, generation, body type, engine (code, fuel, power, displacement),
  production years. Stable OpenCarDB IDs, never proprietary K-types.
- **Part type** — own taxonomy (e.g. oil filter, air filter) with criteria
  definitions (dimensions, thread, position, fitting notes).
- **Brand** — parts manufacturer or own-label brand; claimable profile.
- **Part** — brand + article number, part type, criteria values, EAN where
  known and lawful to publish.
- **Fitment assertion** — part ↔ vehicle variant, with:
  - source type (manufacturer / shop / workshop / community / public data),
  - contributor, date, evidence reference,
  - confidence (confirmed / probable / disputed),
  - status and full correction history.
- **Cross-reference** — OE number ↔ part, part ↔ part equivalence, each with
  confidence (confirmed equivalent vs. probable) and provenance.
- **Contributor** — person, shop or brand account; reputation from accepted
  corrections.

Rules:

- Nothing enters the public database without provenance (DATA_POLICY.md).
- Missing data stays missing. Uncertain stays marked uncertain.
- IDs are forever; merged entities redirect, never disappear silently.
