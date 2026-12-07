-- Manual verification of match_variants against the adobo×3 fixture.
-- Run in Supabase SQL editor after all migrations and seed files are applied.
--
-- Expected results (staples_on = true, max_missing = 2):
--
-- Pantry A (chicken, potato, tomato, garlic, onion):
--   Tagalog Chicken Adobo  → cook_now or missing_few (bay leaf missing)
--   Kapampangan White Adobo → missing_few (vinegar covered by staple; check ingredients)
--   Ilocano Pork Adobo     → missing_few (pork missing)
--
-- Pantry B (pork, vinegar, soy sauce, garlic, peppercorn):
--   Ilocano Pork Adobo     → cook_now or missing_few
--   Tagalog Chicken Adobo  → missing_few (chicken missing)
--
-- Pantry C (rice, egg):
--   All variants missing_few or excluded (>2 missing)

-- ── Helpers: resolve ingredient names to UUIDs ───────────────────────────────

-- (copy these UUIDs from the query results below, or use inline subqueries)

-- ── Pantry A: chicken, potato, tomato, garlic, onion ────────────────────────
SELECT variant_title, group_name, bucket, score, missing_count, missing_names, swap_names
FROM match_variants(
  ARRAY(
    SELECT id FROM ingredient_master WHERE name IN ('chicken','potato','tomato','garlic','onion')
  ),
  true,   -- staples on
  2       -- max missing
)
ORDER BY missing_count, score DESC;

-- ── Pantry B: pork, vinegar, soy sauce, garlic, peppercorn ──────────────────
-- Note: "peppercorn" is an alias of "black pepper" (resolved via search_ingredients).
-- For this test, use "black pepper" directly:
SELECT variant_title, group_name, bucket, score, missing_count, missing_names, swap_names
FROM match_variants(
  ARRAY(
    SELECT id FROM ingredient_master WHERE name IN ('pork','vinegar','soy sauce','garlic','black pepper')
  ),
  true,
  2
)
ORDER BY missing_count, score DESC;

-- ── Pantry C: rice, egg ──────────────────────────────────────────────────────
SELECT variant_title, group_name, bucket, score, missing_count, missing_names, swap_names
FROM match_variants(
  ARRAY(
    SELECT id FROM ingredient_master WHERE name IN ('rice','eggs')
  ),
  true,
  2
)
ORDER BY missing_count, score DESC;

-- ── Staples-off sanity check (Pantry A, staples off) ─────────────────────────
-- Garlic and onion are already in pantry A, but soy sauce, vinegar, etc. will now count
-- as missing for Tagalog Chicken Adobo.
SELECT variant_title, group_name, bucket, score, missing_count, missing_names
FROM match_variants(
  ARRAY(
    SELECT id FROM ingredient_master WHERE name IN ('chicken','potato','tomato','garlic','onion')
  ),
  false,  -- staples OFF
  2
)
ORDER BY missing_count, score DESC;
