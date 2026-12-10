-- =============================================================
-- F52: variant_cost(variant_id, servings, pantry_ids, user_id)
--
-- Returns the estimated cost (₱) of cooking a variant.
-- Price priority per ingredient:
--   1. User's latest price ≤ stale_days old     → fresh
--   2. User's latest price > stale_days old      → stale (flagged)
--   3. DA/PSA reference price (most recent NCR)  → reference
--   4. No price at all                            → partial
--
-- Cost modes (from user_settings):
--   'extra' — ingredients already in pantry_ids cost ₱0
--   'full'  — all ingredients counted
--
-- Staples: excluded from cost unless user_settings.include_staples = true.
-- Optional ingredients are excluded from cost (same as nutrition).
-- "To taste" rows (qty IS NULL) are excluded.
-- =============================================================

CREATE OR REPLACE FUNCTION variant_cost(
  p_variant_id uuid,
  p_servings   int     DEFAULT 1,
  p_pantry_ids uuid[]  DEFAULT '{}',
  p_user_id    uuid    DEFAULT auth.uid()
)
RETURNS TABLE (
  total_php       numeric,
  per_serving_php numeric,
  is_partial      bool,
  -- 'fresh', 'stale', 'reference', or 'none' — worst source across all ingredients
  price_source    text
)
LANGUAGE sql STABLE SECURITY DEFINER AS $$
  WITH settings AS (
    SELECT
      COALESCE(cost_mode,       'extra') AS cost_mode,
      COALESCE(include_staples, false)   AS include_staples,
      COALESCE(stale_days,      30)      AS stale_days
    FROM user_settings
    WHERE user_id = p_user_id
  ),
  s AS (SELECT * FROM settings UNION ALL
        SELECT 'extra', false, 30 LIMIT 1),   -- default when no settings row
  v AS (
    SELECT base_servings FROM variants WHERE id = p_variant_id
  ),
  -- Rows to cost: required, non-optional, non-to-taste
  rows AS (
    SELECT
      vi.ingredient_id,
      vi.qty,
      vi.unit,
      im.grams_per_unit,
      im.is_staple,
      -- In 'extra' mode, ingredients in the pantry cost nothing
      (s.cost_mode = 'extra' AND vi.ingredient_id = ANY(p_pantry_ids)) AS is_in_pantry,
      (s.include_staples = false AND im.is_staple)                      AS is_excluded_staple
    FROM variant_ingredients vi
    JOIN ingredient_master   im ON im.id = vi.ingredient_id
    CROSS JOIN s
    WHERE vi.variant_id = p_variant_id
      AND vi.optional   = false
      AND vi.qty        IS NOT NULL
  ),
  -- Best price per ingredient (priority chain)
  best_prices AS (
    SELECT
      r.ingredient_id,
      r.qty,
      r.unit,
      r.grams_per_unit,
      r.is_in_pantry,
      r.is_excluded_staple,
      COALESCE(up.price_per_base, ref.price_per_base) AS price_per_base,
      CASE
        WHEN r.is_in_pantry OR r.is_excluded_staple      THEN 'free'
        WHEN up.id IS NOT NULL AND up.observed_on >= CURRENT_DATE - s.stale_days
                                                          THEN 'fresh'
        WHEN up.id IS NOT NULL                            THEN 'stale'
        WHEN ref.id IS NOT NULL                           THEN 'reference'
        ELSE                                                   'none'
      END AS source_tier
    FROM rows r
    CROSS JOIN s
    -- Latest user price
    LEFT JOIN LATERAL (
      SELECT id, price_per_base, observed_on
      FROM   ingredient_prices
      WHERE  user_id       = p_user_id
        AND  ingredient_id = r.ingredient_id
      ORDER  BY observed_on DESC
      LIMIT  1
    ) up ON true
    -- Most recent NCR reference price as fallback
    LEFT JOIN LATERAL (
      SELECT id, price_per_base
      FROM   price_references
      WHERE  ingredient_id = r.ingredient_id
        AND  (region_code = '13' OR region_code IS NULL)
      ORDER  BY week_start DESC
      LIMIT  1
    ) ref ON true
  ),
  -- Cost per ingredient row (qty converted to base unit)
  costs AS (
    SELECT
      source_tier,
      CASE
        WHEN is_in_pantry OR is_excluded_staple OR price_per_base IS NULL THEN 0
        -- Convert recipe qty+unit to the ingredient base unit's quantity.
        -- _ingredient_grams gives us grams; we divide by grams_per_unit to get
        -- "how many base units" (e.g. 500g ÷ 1000 g/kg = 0.5 kg).
        ELSE ROUND(
          _ingredient_grams(qty, unit, grams_per_unit)
          / COALESCE(NULLIF(grams_per_unit, 0), 100)
          * price_per_base,
          2
        )
      END AS line_cost,
      (source_tier = 'none' AND NOT is_in_pantry AND NOT is_excluded_staple) AS is_missing
    FROM best_prices
  ),
  agg AS (
    SELECT
      SUM(line_cost)         AS total_base,
      bool_or(is_missing)    AS is_partial,
      -- Worst tier across all ingredients (none > reference > stale > fresh > free)
      CASE
        WHEN bool_or(source_tier = 'none')      THEN 'none'
        WHEN bool_or(source_tier = 'reference') THEN 'reference'
        WHEN bool_or(source_tier = 'stale')     THEN 'stale'
        ELSE                                         'fresh'
      END AS price_source
    FROM costs
  )
  SELECT
    ROUND(agg.total_base / v.base_servings * p_servings, 2) AS total_php,
    ROUND(agg.total_base / v.base_servings,              2) AS per_serving_php,
    agg.is_partial,
    agg.price_source
  FROM agg
  CROSS JOIN v
$$;
