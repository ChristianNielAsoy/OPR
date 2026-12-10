-- =============================================================
-- F67: ingredient-level notes with adjusted amounts.
-- F68: "add gradually" hints per ingredient row.
-- =============================================================

-- ── F67: variant_notes additions ──────────────────────────────────────────────
-- variant_ingredient_id links a note to one specific ingredient row.
-- adjust_qty / adjust_unit store the user's corrected amount.
-- pinned = true means the note always shows at the top of the recipe page.

ALTER TABLE variant_notes
  ADD COLUMN IF NOT EXISTS variant_ingredient_id  uuid    REFERENCES variant_ingredients (id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS adjust_qty             numeric CHECK (adjust_qty > 0),
  ADD COLUMN IF NOT EXISTS adjust_unit            text,
  ADD COLUMN IF NOT EXISTS pinned                 bool    NOT NULL DEFAULT false;

-- Index for "fetch notes for a specific ingredient row" (prep checklist lookup)
CREATE INDEX IF NOT EXISTS variant_notes_ingredient
  ON variant_notes (variant_ingredient_id)
  WHERE variant_ingredient_id IS NOT NULL;

-- ── F68: add_gradually on variant_ingredients ─────────────────────────────────
-- Flags an ingredient row as one that should be added in stages and tasted.
-- Applies to salt, patis, vinegar, sugar, chili, and similar balance seasonings.
-- False by default; set per row in the add/edit recipe form.

ALTER TABLE variant_ingredients
  ADD COLUMN IF NOT EXISTS add_gradually bool NOT NULL DEFAULT false;
