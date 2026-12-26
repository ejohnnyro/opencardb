-- OpenCarDB schema draft 0001 (design phase, not production)
-- PostgreSQL. Own stable IDs everywhere; no proprietary identifiers as keys.

CREATE TABLE contributors (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kind        TEXT NOT NULL CHECK (kind IN ('person','shop','brand','workshop','system')),
    display_name TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE brands (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        TEXT NOT NULL,
    slug        TEXT NOT NULL UNIQUE,
    claimed_by  BIGINT REFERENCES contributors(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE vehicle_makes (
    id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE
);

CREATE TABLE vehicle_models (
    id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    make_id BIGINT NOT NULL REFERENCES vehicle_makes(id),
    name    TEXT NOT NULL,
    slug    TEXT NOT NULL,
    UNIQUE (make_id, slug)
);

CREATE TABLE vehicle_variants (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id      BIGINT NOT NULL REFERENCES vehicle_models(id),
    generation    TEXT,
    body_type     TEXT,
    engine_code   TEXT,
    fuel          TEXT,
    power_kw      INTEGER,
    displacement_cc INTEGER,
    year_from     INTEGER,
    year_to       INTEGER
);

CREATE TABLE part_types (
    id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      TEXT NOT NULL,
    slug      TEXT NOT NULL UNIQUE,
    parent_id BIGINT REFERENCES part_types(id)
);

CREATE TABLE parts (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    brand_id      BIGINT NOT NULL REFERENCES brands(id),
    article_number TEXT NOT NULL,
    part_type_id  BIGINT NOT NULL REFERENCES part_types(id),
    ean           TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (brand_id, article_number)
);

-- A fitment link is an assertion with provenance, not a bare fact.
CREATE TABLE fitment_assertions (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id       BIGINT NOT NULL REFERENCES parts(id),
    vehicle_variant_id BIGINT NOT NULL REFERENCES vehicle_variants(id),
    source_type   TEXT NOT NULL CHECK (source_type IN
                    ('manufacturer','shop','workshop','community','public_data')),
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    confidence    TEXT NOT NULL DEFAULT 'probable' CHECK (confidence IN
                    ('confirmed','probable','disputed')),
    status        TEXT NOT NULL DEFAULT 'active' CHECK (status IN
                    ('active','superseded','rejected','hidden')),
    evidence      TEXT,
    fitting_notes TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE cross_references (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_id       BIGINT NOT NULL REFERENCES parts(id),
    ref_kind      TEXT NOT NULL CHECK (ref_kind IN ('oe','equivalent_part')),
    ref_value     TEXT NOT NULL,
    source_type   TEXT NOT NULL,
    contributor_id BIGINT NOT NULL REFERENCES contributors(id),
    confidence    TEXT NOT NULL DEFAULT 'probable' CHECK (confidence IN
                    ('confirmed','probable','disputed')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
