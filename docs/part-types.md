# Part-type taxonomy

Status: design draft, 2026-12-26. Machine-readable seed:
[../taxonomy/filters.yaml](../taxonomy/filters.yaml). Companions:
[data-model.md](data-model.md), [DATA_SOURCES.md](DATA_SOURCES.md).

## Rules

1. **Our own tree.** Designed from how parts are identified and fitted,
   not copied from any proprietary catalogue structure. Criteria design
   may reference ETIM (open, attribution) for inspiration; the tree,
   codes and structure are ours.
2. **A part type is what the part is, not where it sells.** Marketing
   categories ("winter essentials", "tuning") never enter the taxonomy.
3. **Criteria decide identity.** Two parts of the same type are
   distinguishable by their criteria values (thread, dimensions, media).
   If a criterion is needed to tell parts apart or to verify fitment, it
   belongs in the type definition.
4. **Controlled codes, SI units.** Criterion codes are stable snake_case,
   units are explicit (mm, bar, µm), enum values are closed lists.
   Free-text criteria are a bug.
5. **Names:** English master, Romanian and German from day one, community
   translations after. Slugs derive from English names and never change.
6. **Kits are parts too.** A service kit is its own part type instance
   with components listed; components keep their own identity/fitment.
7. **Grow category by category.** A new branch ships complete: types,
   criteria, enums, names, example parts. Filters first (MVP), then
   brakes (particularities-heavy), then the rest by parc impact.

## Filters branch (MVP)

```
filters
├── oil-filter            spin-on and cartridge variants via criteria
├── air-filter            engine air intake
├── cabin-filter          pollen / activated carbon / HEPA
├── fuel-filter           petrol and diesel, with/without water sensor
├── transmission-filter   automatic gearbox, usually with gasket kit flag
├── hydraulic-filter      steering / suspension hydraulics
└── coolant-filter        heavy-duty mostly; included for completeness
```

Shared criteria (all filter types): `filter_media` where relevant,
`height_mm`, `outer_diameter_mm`, `inner_diameter_mm`, `length_mm`,
`width_mm` (panel filters), `fitting_position` (engine bay / underbody /
cabin / tank), `kit` boolean.

Type-specific highlights:

- **Oil filter:** `thread` (e.g. M20x1.5), `seal_diameter_mm`,
  `bypass_valve_bar`, `anti_drainback_valve` boolean, `housing_type`
  enum (spin-on / cartridge), `wrench_size_mm`.
- **Air filter:** `shape` enum (panel / round / cylindrical / conical),
  `seal_type`.
- **Cabin filter:** `media_type` enum (particle / activated-carbon /
  hepa / biofunctional), `shape` enum (panel / trapezoidal / round).
- **Fuel filter:** `connection_type` enum (thread / quick-connect /
  hose / cartridge), `thread`, `water_sensor_port` boolean,
  `heating` boolean, `filtration_um`.
- **Transmission filter:** `gasket_included` boolean, `bolt_count`.
- **Hydraulic filter:** `thread`, `bypass_valve_bar`, `filtration_um`.

Full definitions with data types, units, enums and required flags:
`taxonomy/filters.yaml`. Required = needed for a part to be publishable
in that type; everything else is enrichment.

## What criteria are not

- Not fitment: "fits Logan 1.5 dCi" is an assertion, not a criterion.
- Not marketing: "premium", "long-life" claims stay out unless measurable
  (then they get a criterion with a unit and a source).
- Not price/stock/supplier: never, by policy.

## Next branches (order proposal)

1. Brakes — discs, pads, drums, shoes, calipers; particularities
   (brake system, disc diameter, caliper manufacturer) already modelled.
2. Suspension & steering — shock absorbers, arms, joints, bearings.
3. Engine — belts, tensioners, water pumps, gaskets.
4. Electrical — alternators, starters, batteries, sensors, bulbs.
5. Exhaust, cooling, transmission/clutch, body, tyres/oils (different
   assertion shape; separate design).

## Open questions

1. Required-criteria strictness at import: reject part, or publish as
   incomplete with visible gaps? (Proposal: publish incomplete, gaps
   visible, brand quality report shows them.)
2. Criterion value conflicts display (brand vs workshop measurement) —
   same open question as in data-model.md.
3. ETIM mapping table: publish a crosswalk for interoperability, with
   attribution, once filters branch stabilises?
