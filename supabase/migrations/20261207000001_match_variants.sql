-- match_variants: core pantry-to-recipe matcher (F01, F02, F04, F10).
--
-- Given a list of pantry ingredient IDs, returns all variants that can be
-- cooked (or nearly cooked) from those ingredients, ranked by score.
--
-- Scoring weights: main=3, aromatic=2, seasoning=1, garnish=0.5.
-- A swap-covered ingredient counts at 70% of its full weight.
--
-- Parent/child expansion (F03.3):
--   - Child in pantry  → parent is also treated as available.
--   - Parent in pantry → all its children are also available.
--
-- Buckets (F02):
--   cook_now    — 0 missing, no swaps needed
--   needs_swap  — 0 missing only because swap(s) fill the gap
--   missing_few — 1..max_missing genuinely missing
--   Variants with more than max_missing missing are excluded entirely.
--
-- Swaps: only quality = 'exact' or 'good' are accepted (F10).
-- Optional ingredients never count as missing (F02.2).
-- Staples are added to the working pantry when staples_on = true (F04).

CREATE OR REPLACE FUNCTION match_variants(
  pantry_ids  uuid[],
  staples_on  bool,
  max_missing int DEFAULT 2
)
RETURNS TABLE (
  variant_id    uuid,
  dish_name     text,
  variant_title text,
  group_name    text,
  bucket        text,
  score         numeric,
  missing_count int,
  missing_names text[],
  swap_names    text[]
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
  WITH

  -- 1. Base pantry: caller-supplied IDs, plus all staples when flag is on.
  base_pantry AS (
    SELECT unnest(COALESCE(pantry_ids, ARRAY[]::uuid[])) AS iid
    UNION
    SELECT id FROM ingredient_master WHERE is_staple AND staples_on
  ),

  -- 2. Bidirectional ingredient expansion (F03.3):
  --    - If pantry has a child (e.g. chicken thigh), include its parent.
  --    - If pantry has a parent (e.g. chicken), include all direct children.
  expanded_pantry AS (
    SELECT iid FROM base_pantry
    UNION
    -- child → parent
    SELECT im.parent_id
    FROM   base_pantry bp
    JOIN   ingredient_master im ON im.id = bp.iid
    WHERE  im.parent_id IS NOT NULL
    UNION
    -- parent → all direct children
    SELECT im.id
    FROM   base_pantry bp
    JOIN   ingredient_master im ON im.parent_id = bp.iid
  ),

  -- 3. Classify every non-optional variant ingredient as have / swap / missing.
  classified AS (
    SELECT
      vi.variant_id,
      vi.role,
      im.name            AS ingredient_name,
      (ep.iid IS NOT NULL) AS in_pantry,
      s.substitute_id    AS swap_id,
      sim.name           AS swap_name
    FROM variant_ingredients vi
    JOIN ingredient_master im ON im.id = vi.ingredient_id
    -- check direct coverage
    LEFT JOIN expanded_pantry ep ON ep.iid = vi.ingredient_id
    -- look for a qualifying swap only when the ingredient is not in pantry
    LEFT JOIN LATERAL (
      SELECT s2.substitute_id
      FROM   substitutions s2
      WHERE  s2.ingredient_id = vi.ingredient_id
        AND  s2.quality IN ('exact', 'good')
        AND  EXISTS (
               SELECT 1
               FROM   expanded_pantry ep2
               WHERE  ep2.iid = s2.substitute_id
             )
      LIMIT 1
    ) s ON (ep.iid IS NULL)
    LEFT JOIN ingredient_master sim ON sim.id = s.substitute_id
    WHERE vi.optional = false
  ),

  -- 4. Aggregate counts and score per variant.
  stats AS (
    SELECT
      variant_id,
      COUNT(*) FILTER (WHERE NOT in_pantry AND swap_id IS NULL    )::int AS real_missing,
      COUNT(*) FILTER (WHERE NOT in_pantry AND swap_id IS NOT NULL)::int AS swap_count,
      COALESCE(SUM(
        CASE role
          WHEN 'main'      THEN 3.0
          WHEN 'aromatic'  THEN 2.0
          WHEN 'seasoning' THEN 1.0
          WHEN 'garnish'   THEN 0.5
          ELSE                  0.0
        END
        *
        CASE
          WHEN in_pantry         THEN 1.0
          WHEN swap_id IS NOT NULL THEN 0.7
          ELSE                       0.0
        END
      ), 0) AS score,
      array_agg(ingredient_name ORDER BY ingredient_name)
        FILTER (WHERE NOT in_pantry AND swap_id IS NULL    ) AS missing_names,
      array_agg(swap_name        ORDER BY swap_name)
        FILTER (WHERE NOT in_pantry AND swap_id IS NOT NULL) AS swap_names
    FROM classified
    GROUP BY variant_id
  )

  -- 5. Join metadata and assign bucket.
  SELECT
    v.id                AS variant_id,
    d.name              AS dish_name,
    v.title             AS variant_title,
    g.name              AS group_name,
    CASE
      WHEN st.real_missing = 0 AND st.swap_count = 0 THEN 'cook_now'
      WHEN st.real_missing = 0                        THEN 'needs_swap'
      ELSE                                                 'missing_few'
    END                 AS bucket,
    st.score,
    st.real_missing     AS missing_count,
    COALESCE(st.missing_names, ARRAY[]::text[]) AS missing_names,
    COALESCE(st.swap_names,    ARRAY[]::text[]) AS swap_names
  FROM stats st
  JOIN variants v  ON v.id  = st.variant_id
  JOIN dishes   d  ON d.id  = v.dish_id
  LEFT JOIN groups g ON g.id = v.group_id
  WHERE st.real_missing <= max_missing
  ORDER BY st.real_missing ASC, st.score DESC;
$$;
