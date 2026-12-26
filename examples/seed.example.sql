-- OpenCarDB seed example: fictional brand/part, real model names for shape only.
-- Run after schema/0001_init.sql. Demonstrates provenance, confidence,
-- negative fitment, conflict flagging and the summary view.

BEGIN;

INSERT INTO contributors (kind, display_name) VALUES
  ('system',   'OpenCarDB seed'),
  ('brand',    'EXAMPLE-BRAND data team'),
  ('workshop', 'Example Workshop');

INSERT INTO sources (source_type, owner, licence, declaration) VALUES
  ('public_dataset', 'EEA / RDW / Traficom (example)', 'CC BY 4.0 / CC0',
   'Open data, aggregated to variants'),
  ('brand_feed', 'EXAMPLE-BRAND', 'ODbL contributor agreement (example)',
   'We own this data and license it under ODbL'),
  ('workshop', 'Example Workshop', 'ODbL contributor terms (example)',
   'From our own fitting records');

INSERT INTO vehicle_makes (name, slug, country) VALUES ('Dacia', 'dacia', 'RO');
INSERT INTO vehicle_models (make_id, name, slug)
  SELECT id, 'Logan', 'logan' FROM vehicle_makes WHERE slug = 'dacia';
INSERT INTO vehicle_generations (model_id, name, slug, year_from, year_to)
  SELECT id, 'Logan II', 'logan-ii', 2012, 2020 FROM vehicle_models WHERE slug = 'logan';

INSERT INTO vehicle_variants
  (model_id, generation_id, body_type, engine_code, fuel, displacement_cc, power_kw, year_from, year_to)
SELECT m.id, g.id, 'saloon', 'K9K', 'diesel', 1461, 66, 2012, 2020
FROM vehicle_models m JOIN vehicle_generations g ON g.model_id = m.id
WHERE m.slug = 'logan' AND g.slug = 'logan-ii';

INSERT INTO brands (name, slug, claim_status) VALUES ('EXAMPLE-BRAND', 'example-brand', 'claimed');
INSERT INTO part_types (name, slug) VALUES ('Filters', 'filters');
INSERT INTO part_types (parent_id, name, slug)
  SELECT id, 'Oil filter', 'oil-filter' FROM part_types WHERE slug = 'filters';

INSERT INTO criteria (part_type_id, code, label, data_type, unit)
SELECT id, 'thread', 'Thread', 'text', NULL FROM part_types WHERE slug = 'oil-filter'
UNION ALL
SELECT id, 'height_mm', 'Height', 'number', 'mm' FROM part_types WHERE slug = 'oil-filter';

INSERT INTO parts (brand_id, article_number, article_number_norm, part_type_id)
SELECT b.id, 'EX-1001', 'EX1001', t.id
FROM brands b, part_types t
WHERE b.slug = 'example-brand' AND t.slug = 'oil-filter';

INSERT INTO part_criteria_values (part_id, criterion_id, value_text, source_id, contributor_id)
SELECT p.id, c.id, 'M20x1.5', 2, 2
FROM parts p, criteria c
WHERE p.article_number_norm = 'EX1001' AND c.code = 'thread';

-- Brand-confirmed fitment.
INSERT INTO fitment_assertions
  (part_id, vehicle_variant_id, polarity, confidence, evidence, source_id, contributor_id)
SELECT p.id, v.id, 'fits', 'confirmed', 'Brand feed 2026-12 (example)', 2, 2
FROM parts p, vehicle_variants v
WHERE p.article_number_norm = 'EX1001' AND v.engine_code = 'K9K';

-- Workshop reports the opposite: conflict must surface, not overwrite.
INSERT INTO fitment_assertions
  (part_id, vehicle_variant_id, polarity, confidence, evidence, source_id, contributor_id)
SELECT p.id, v.id, 'does_not_fit', 'probable',
       'Workshop: thread mismatch on facelift (example)', 3, 3
FROM parts p, vehicle_variants v
WHERE p.article_number_norm = 'EX1001' AND v.engine_code = 'K9K';

-- OE cross-reference (fictional number).
INSERT INTO oe_references
  (part_id, oe_number, oe_number_norm, confidence, source_id, contributor_id)
SELECT id, 'EX OE 000 001', 'EXOE000001', 'confirmed', 2, 2
FROM parts WHERE article_number_norm = 'EX1001';

-- Particularities: same YMM + engine, two brake systems, disc fits only one.
INSERT INTO variant_attribute_definitions (code, label, allowed_values) VALUES
  ('brake_system', 'Brake system', ARRAY['EXAMPLE-A','EXAMPLE-B']),
  ('brake_disc_diameter_mm', 'Front brake disc diameter (mm)', NULL);

INSERT INTO variant_attributes (variant_id, attribute_code, value_text, source_id, contributor_id)
SELECT id, 'brake_system', 'EXAMPLE-A', 1, 1 FROM vehicle_variants WHERE engine_code = 'K9K';

INSERT INTO part_types (name, slug) VALUES ('Brakes', 'brakes');
INSERT INTO part_types (parent_id, name, slug)
  SELECT id, 'Brake disc', 'brake-disc' FROM part_types WHERE slug = 'brakes';

INSERT INTO parts (brand_id, article_number, article_number_norm, part_type_id)
SELECT b.id, 'EX-DISC-260', 'EXDISC260', t.id
FROM brands b, part_types t
WHERE b.slug = 'example-brand' AND t.slug = 'brake-disc';

WITH a AS (
  INSERT INTO fitment_assertions
    (part_id, vehicle_variant_id, polarity, confidence, evidence, source_id, contributor_id)
  SELECT p.id, v.id, 'fits', 'confirmed', 'Brand feed: only brake system EXAMPLE-A', 2, 2
  FROM parts p, vehicle_variants v
  WHERE p.article_number_norm = 'EXDISC260' AND v.engine_code = 'K9K'
  RETURNING id
)
INSERT INTO fitment_qualifiers (assertion_id, qualifier_code, value_text)
SELECT id, 'brake_system', 'EXAMPLE-A' FROM a;

WITH a AS (
  INSERT INTO fitment_assertions
    (part_id, vehicle_variant_id, polarity, confidence, evidence, source_id, contributor_id)
  SELECT p.id, v.id, 'does_not_fit', 'confirmed', 'Brand feed: not for brake system EXAMPLE-B', 2, 2
  FROM parts p, vehicle_variants v
  WHERE p.article_number_norm = 'EXDISC260' AND v.engine_code = 'K9K'
  RETURNING id
)
INSERT INTO fitment_qualifiers (assertion_id, qualifier_code, value_text)
SELECT id, 'brake_system', 'EXAMPLE-B' FROM a;

COMMIT;

-- Demo queries ---------------------------------------------------------------
-- 1. Summary with conflict flag (expect has_conflict = true):
--    SELECT * FROM fitment_summary;
-- 2. Parts for a variant:
--    SELECT * FROM current_fitment WHERE vehicle_variant_id = 1;
-- 3. Lookup by normalized number:
--    SELECT * FROM part_search WHERE article_number_norm = 'EX1001';
