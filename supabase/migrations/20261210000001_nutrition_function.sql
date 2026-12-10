-- =============================================================
-- F57: variant_nutrition(variant_id, servings)
--
-- Returns per-serving macros computed from ingredient_master
-- nutrition columns. Uses variants.nutrition_override (jsonb) when
-- present — useful when PhilFCT has a whole-dish entry.
--
-- is_partial = true when any ingredient with a qty has no
-- nutrition data, so the caller can show a "partial" badge.
-- "To taste" rows (qty IS NULL) are skipped entirely.
-- =============================================================

-- ── Helper: qty + unit → grams ────────────────────────────────────────────────
-- Standard volume/weight conversions. For piece-based units (pc, clove, stalk,
-- head, bunch, etc.) falls back to ingredient_master.grams_per_unit.
-- Returns NULL when qty is NULL (to-taste rows).

CREATE OR REPLACE FUNCTION _ingredient_grams(
  qty            numeric,
  unit           text,
  grams_per_unit numeric
) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$
  SELECT qty * CASE lower(trim(unit))
    -- weight
    WHEN 'g'       THEN 1
    WHEN 'gram'    THEN 1
    WHEN 'grams'   THEN 1
    WHEN 'kg'      THEN 1000
    WHEN 'oz'      THEN 28.3495
    WHEN 'lb'      THEN 453.592
    -- volume (approximated as water density; good enough for sauces/liquids)
    WHEN 'ml'      THEN 1
    WHEN 'l'       THEN 1000
    WHEN 'liter'   THEN 1000
    WHEN 'litre'   THEN 1000
    WHEN 'tsp'     THEN 4.92892
    WHEN 'tbsp'    THEN 14.7868
    WHEN 'cup'     THEN 236.588
    -- piece-based: use grams_per_unit from ingredient_master
    ELSE COALESCE(grams_per_unit, 100)
  END
$$;

-- ── variant_nutrition ─────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION variant_nutrition(
  p_variant_id uuid,
  p_servings   int DEFAULT 1
)
RETURNS TABLE (
  kcal_per_serving  numeric,
  protein_g         numeric,
  carbs_g           numeric,
  fat_g             numeric,
  sodium_mg         numeric,
  is_partial        bool
)
LANGUAGE sql STABLE AS $$
  WITH v AS (
    SELECT base_servings, nutrition_override
    FROM   variants
    WHERE  id = p_variant_id
  ),
  -- When a manual override exists, return it directly (scaled to p_servings).
  override AS (
    SELECT
      (nutrition_override->>'kcal')::numeric     AS kcal,
      (nutrition_override->>'protein_g')::numeric AS protein,
      (nutrition_override->>'carbs_g')::numeric   AS carbs,
      (nutrition_override->>'fat_g')::numeric     AS fat,
      (nutrition_override->>'sodium_mg')::numeric AS sodium
    FROM v
    WHERE nutrition_override IS NOT NULL
  ),
  -- Per-ingredient contribution (grams × nutrient density).
  ingredient_rows AS (
    SELECT
      _ingredient_grams(vi.qty, vi.unit, im.grams_per_unit)
        * COALESCE(im.edible_pct, 100) / 100  AS edible_g,
      im.kcal_per_100g,
      im.protein_g     AS prot,
      im.carbs_g       AS carbs,
      im.fat_g         AS fat,
      im.sodium_mg     AS sodium,
      -- partial flag: qty-bearing row with no nutrition data
      (vi.qty IS NOT NULL AND im.kcal_per_100g IS NULL) AS is_missing
    FROM variant_ingredients vi
    JOIN ingredient_master   im ON im.id = vi.ingredient_id
    WHERE vi.variant_id = p_variant_id
      AND vi.qty IS NOT NULL        -- skip to-taste rows
      AND vi.optional = false       -- optional ingredients not counted
  ),
  totals AS (
    SELECT
      SUM(edible_g * kcal_per_100g  / 100) AS t_kcal,
      SUM(edible_g * prot           / 100) AS t_protein,
      SUM(edible_g * carbs          / 100) AS t_carbs,
      SUM(edible_g * fat            / 100) AS t_fat,
      SUM(edible_g * sodium         / 100) AS t_sodium,
      bool_or(is_missing)                  AS is_partial
    FROM ingredient_rows
  )
  -- Override wins; otherwise use computed totals scaled to p_servings.
  SELECT
    CASE
      WHEN o.kcal    IS NOT NULL THEN ROUND(o.kcal    * p_servings, 1)
      ELSE ROUND(t.t_kcal    / (SELECT base_servings FROM v) * p_servings, 1)
    END,
    CASE
      WHEN o.protein IS NOT NULL THEN ROUND(o.protein * p_servings, 1)
      ELSE ROUND(t.t_protein / (SELECT base_servings FROM v) * p_servings, 1)
    END,
    CASE
      WHEN o.carbs   IS NOT NULL THEN ROUND(o.carbs   * p_servings, 1)
      ELSE ROUND(t.t_carbs   / (SELECT base_servings FROM v) * p_servings, 1)
    END,
    CASE
      WHEN o.fat     IS NOT NULL THEN ROUND(o.fat     * p_servings, 1)
      ELSE ROUND(t.t_fat     / (SELECT base_servings FROM v) * p_servings, 1)
    END,
    CASE
      WHEN o.sodium  IS NOT NULL THEN ROUND(o.sodium  * p_servings, 1)
      ELSE ROUND(t.t_sodium  / (SELECT base_servings FROM v) * p_servings, 1)
    END,
    CASE WHEN o.kcal IS NOT NULL THEN false ELSE COALESCE(t.is_partial, false) END
  FROM totals t
  LEFT JOIN override o ON true
$$;
