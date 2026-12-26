-- OpenCarDB schema v1 (design draft, not production)
-- PostgreSQL 15+. Own stable IDs everywhere; no proprietary identifiers as keys.
-- Companion document: docs/data-model.md

BEGIN;

-- ---------------------------------------------------------------- people --
CREATE TABLE contributors (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kind         TEXT NOT NULL CHECK (kind IN ('person','shop','brand','workshop','system')),
    display_name TEXT NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ------------------------------------------------------------- provenance --
-- One record per import batch / agreement. No provenance, no import.
CREATE TABLE sources (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_type     TEXT NOT NULL CHECK (source_type IN
                      ('brand_feed','manufacturer_catalogue','public_dataset',
                       'shop','workshop','community','derived')),
    owner           TEXT NOT NULL,             -- who the data belongs to
    licence         TEXT,                      -- e.g. 'CC0', 'CC BY 4.0', 'ODbL contributor agreement'
    agreement_ref   TEXT,                      -- contract / permission reference
    declaration     TEXT,                      -- contributor's right-to-share declaration
    obtained_at     DATE,
    transformation  TEXT,                      -- what we did to the raw data
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- --------------------------------------------------------------- vehicles --
CREATE TABLE vehicle_makes (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       TEXT NOT NULL,
    slug       TEXT NOT NULL UNIQUE,
    country    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE vehicle_models (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    make_id    BIGINT NOT NULL REFERENCES vehicle_makes(id),
    name       TEXT NOT NULL,
    slug       TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (make_id, slug)
);

CREATE TABLE vehicle_generations (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id   BIGINT NOT NULL REFERENCES vehicle_models(id),
    name       TEXT NOT NULL,                  -- e.g. 'Logan II', 'Golf VII facelift'
    slug       TEXT NOT NULL,
    year_from  INTEGER CHECK (year_from BETWEEN 1885 AND 2100),
    year_to    INTEGER CHECK (year_to   BETWEEN 1885 AND 2100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (model_id, slug),
    CHECK (year_to IS NULL OR year_from IS NULL OR year_to >= year_from)
);

-- The fitment target.
CREATE TABLE vehicle_variants (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id        BIGINT NOT NULL REFERENCES vehicle_models(id),
    generation_id   BIGINT REFERENCES vehicle_generations(id),
    body_type       TEXT,                      -- hatchback, estate, suv, van, ...
    engine_code     TEXT,
    fuel            TEXT,                      -- petrol, diesel, hybrid, electric, lpg, ...
    displacement_cc INTEGER CHECK (displacement_cc > 0),
    power_kw        INTEGER CHECK (power_kw > 0),
    transmission    TEXT,
    drive           TEXT,                      -- fwd, rwd, awd
    year_from       INTEGER CHECK (year_from BETWEEN 1885 AND 2100),
    year_to         INTEGER CHECK (year_to   BETWEEN 1885 AND 2100),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (year_to IS NULL OR year_from IS NULL OR year_to >= year_from)
);
CREATE INDEX vehicle_variants_model_idx ON vehicle_variants (model_id);
CREATE INDEX vehicle_variants_engine_idx ON vehicle_variants (engine_code);

-- Particularities: YMM is not enough. Same year/make/model/engine can ship
-- with 2-3 brake systems, disc diameters, caliper manufacturers, suspensions
-- or option packages. Attribute codes are controlled, values are claims.
CREATE TABLE variant_attribute_definitions (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code           TEXT NOT NULL UNIQUE,       -- brake_system, brake_disc_diameter_mm, ...
    label          TEXT NOT NULL,
    allowed_values TEXT[]
);

CREATE TABLE variant_attributes (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    variant_id     BIGINT NOT NULL REFERENCES vehicle_variants(id),
    attribute_code TEXT NOT NULL REFERENCES variant_attribute_definitions(code),
    value_text     TEXT NOT NULL,
    source_id      BIGINT NOT NULL REFERENCES sources(id),
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    status         TEXT NOT NULL DEFAULT 'active'
                     CHECK (status IN ('active','superseded','rejected','hidden')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX variant_attributes_variant_idx ON variant_attributes (variant_id) WHERE status = 'active';

-- Multilingual names / aliases for taxonomy entities.
CREATE TABLE entity_names (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entity_type TEXT NOT NULL CHECK (entity_type IN
                  ('vehicle_make','vehicle_model','vehicle_generation','part_type')),
    entity_id   BIGINT NOT NULL,
    lang        TEXT NOT NULL,                 -- BCP 47, e.g. 'en', 'ro', 'de'
    name        TEXT NOT NULL,
    kind        TEXT NOT NULL DEFAULT 'primary' CHECK (kind IN ('primary','alias')),
    UNIQUE (entity_type, entity_id, lang, kind, name)
);

-- Lawful external identifiers (attributes, never keys).
CREATE TABLE entity_external_ids (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entity_type TEXT NOT NULL,
    entity_id   BIGINT NOT NULL,
    scheme      TEXT NOT NULL,                 -- wikidata, type_approval, wmi, eea_tvv, ...
    value       TEXT NOT NULL,
    source_id   BIGINT REFERENCES sources(id),
    UNIQUE (entity_type, entity_id, scheme, value)
);

-- ------------------------------------------------------------------ parts --
CREATE TABLE brands (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name         TEXT NOT NULL,
    slug         TEXT NOT NULL UNIQUE,
    claimed_by   BIGINT REFERENCES contributors(id),
    claim_status TEXT NOT NULL DEFAULT 'unclaimed'
                   CHECK (claim_status IN ('unclaimed','pending','claimed')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE part_types (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parent_id  BIGINT REFERENCES part_types(id),
    name       TEXT NOT NULL,
    slug       TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE criteria (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_type_id BIGINT REFERENCES part_types(id),  -- NULL = global criterion
    code         TEXT NOT NULL,                     -- e.g. 'thread', 'height_mm'
    label        TEXT NOT NULL,
    data_type    TEXT NOT NULL CHECK (data_type IN ('number','text','boolean','enum')),
    unit         TEXT,
    allowed_values TEXT[],                          -- for enum
    UNIQUE (part_type_id, code)
);

CREATE TABLE parts (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    brand_id         BIGINT NOT NULL REFERENCES brands(id),
    article_number   TEXT NOT NULL,                 -- as printed by the brand
    article_number_norm TEXT NOT NULL,              -- uppercase, separators stripped
    part_type_id     BIGINT NOT NULL REFERENCES part_types(id),
    ean              TEXT CHECK (ean IS NULL OR ean ~ '^[0-9]{13}$'),
    status           TEXT NOT NULL DEFAULT 'active'
                       CHECK (status IN ('active','discontinued')),
    superseded_by_id BIGINT REFERENCES parts(id),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (brand_id, article_number_norm)
);
CREATE INDEX parts_norm_idx ON parts (article_number_norm);
CREATE INDEX parts_ean_idx  ON parts (ean) WHERE ean IS NOT NULL;

-- Criterion values are claims too: brand value and measured value coexist.
CREATE TABLE part_criteria_values (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id       BIGINT NOT NULL REFERENCES parts(id),
    criterion_id  BIGINT NOT NULL REFERENCES criteria(id),
    value_number  NUMERIC,
    value_text    TEXT,
    value_boolean BOOLEAN,
    source_id     BIGINT NOT NULL REFERENCES sources(id),
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    status        TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active','superseded','rejected','hidden')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (num_nonnulls(value_number, value_text, value_boolean) = 1)
);
CREATE INDEX part_criteria_part_idx ON part_criteria_values (part_id);

-- ------------------------------------------------------------- assertions --
CREATE TABLE fitment_assertions (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id            BIGINT NOT NULL REFERENCES parts(id),
    vehicle_variant_id BIGINT NOT NULL REFERENCES vehicle_variants(id),
    polarity           TEXT NOT NULL DEFAULT 'fits'
                         CHECK (polarity IN ('fits','does_not_fit')),
    confidence         TEXT NOT NULL DEFAULT 'probable'
                         CHECK (confidence IN ('confirmed','probable','disputed')),
    position           TEXT,                   -- front, rear, left, right, ...
    fitting_notes      TEXT,
    evidence           TEXT,                   -- reference / derivation description
    source_id          BIGINT NOT NULL REFERENCES sources(id),
    contributor_id     BIGINT NOT NULL REFERENCES contributors(id),
    status             TEXT NOT NULL DEFAULT 'active'
                         CHECK (status IN ('active','superseded','rejected','hidden')),
    supersedes_id      BIGINT REFERENCES fitment_assertions(id),
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX fitment_part_idx    ON fitment_assertions (part_id)    WHERE status = 'active';
CREATE INDEX fitment_variant_idx ON fitment_assertions (vehicle_variant_id) WHERE status = 'active';

-- Conditions narrowing an assertion: only with brake system X, from chassis
-- Y, excluding option Z, for market W. Qualifiers narrow, never widen.
CREATE TABLE fitment_qualifiers (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assertion_id  BIGINT NOT NULL REFERENCES fitment_assertions(id),
    qualifier_code TEXT NOT NULL,   -- brake_system, chassis_from, chassis_to,
                                    -- production_from, production_to,
                                    -- option_code, excludes_option, market, ...
    value_text    TEXT NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (assertion_id, qualifier_code, value_text)
);
CREATE INDEX fitment_qualifiers_assertion_idx ON fitment_qualifiers (assertion_id);

CREATE TABLE oe_references (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id        BIGINT NOT NULL REFERENCES parts(id),
    oe_make_id     BIGINT REFERENCES vehicle_makes(id),
    oe_number      TEXT NOT NULL,
    oe_number_norm TEXT NOT NULL,
    confidence     TEXT NOT NULL DEFAULT 'probable'
                     CHECK (confidence IN ('confirmed','probable','disputed')),
    evidence       TEXT,
    source_id      BIGINT NOT NULL REFERENCES sources(id),
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    status         TEXT NOT NULL DEFAULT 'active'
                     CHECK (status IN ('active','superseded','rejected','hidden')),
    supersedes_id  BIGINT REFERENCES oe_references(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX oe_ref_norm_idx ON oe_references (oe_number_norm) WHERE status = 'active';
CREATE INDEX oe_ref_part_idx ON oe_references (part_id) WHERE status = 'active';

CREATE TABLE part_equivalences (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id        BIGINT NOT NULL REFERENCES parts(id),
    equivalent_part_id BIGINT NOT NULL REFERENCES parts(id),
    confidence     TEXT NOT NULL DEFAULT 'probable'
                     CHECK (confidence IN ('confirmed','probable','disputed')),
    evidence       TEXT,
    source_id      BIGINT NOT NULL REFERENCES sources(id),
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    status         TEXT NOT NULL DEFAULT 'active'
                     CHECK (status IN ('active','superseded','rejected','hidden')),
    supersedes_id  BIGINT REFERENCES part_equivalences(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (part_id <> equivalent_part_id)
);

CREATE TABLE assertion_reviews (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assertion_type TEXT NOT NULL CHECK (assertion_type IN
                     ('fitment','oe_reference','equivalence','criteria_value')),
    assertion_id   BIGINT NOT NULL,
    reviewer_id    BIGINT NOT NULL REFERENCES contributors(id),
    decision       TEXT NOT NULL CHECK (decision IN ('accept','reject','needs_evidence')),
    note           TEXT,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Duplicate resolution: merged IDs redirect forever.
CREATE TABLE entity_merges (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entity_type    TEXT NOT NULL,
    merged_id      BIGINT NOT NULL,
    survivor_id    BIGINT NOT NULL,
    reason         TEXT,
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (merged_id <> survivor_id)
);

-- -------------------------------------------------------------- read model --
CREATE VIEW current_fitment AS
SELECT * FROM fitment_assertions WHERE status = 'active';

-- Per (part, variant): strongest claim + conflict flag, for API/plugin display.
CREATE VIEW fitment_summary AS
SELECT
    part_id,
    vehicle_variant_id,
    COUNT(*) AS assertion_count,
    BOOL_OR(polarity = 'fits'         AND confidence = 'confirmed') AS confirmed_fits,
    BOOL_OR(polarity = 'does_not_fit' AND confidence = 'confirmed') AS confirmed_not_fits,
    BOOL_OR(polarity = 'fits')         AS any_fits,
    BOOL_OR(polarity = 'does_not_fit') AS any_not_fits,
    (BOOL_OR(polarity = 'fits') AND BOOL_OR(polarity = 'does_not_fit')) AS has_conflict
FROM fitment_assertions
WHERE status = 'active'
GROUP BY part_id, vehicle_variant_id;

CREATE VIEW part_search AS
SELECT p.id, p.brand_id, b.name AS brand_name, p.article_number,
       p.article_number_norm, p.ean, p.part_type_id, p.status
FROM parts p JOIN brands b ON b.id = p.brand_id;

COMMIT;
