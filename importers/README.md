# Importers

CSV/Excel/API importers for brands and shops.

Design goals:

- Accept the file the brand/shop already has; mapping to OpenCarDB taxonomy
  is our problem, assisted by tooling + human review.
- Every import produces a validation report: accepted, rejected, uncertain —
  with reasons. Nothing enters silently.
- The contributor confirms they have the right to share the data
  (see ../DATA_POLICY.md) before anything is published.

See `../examples/` for the target CSV shapes.
