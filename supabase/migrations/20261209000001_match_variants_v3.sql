-- F15: add pantry_hits for usage-based ranking (prefer recipes that use more of your pantry).
-- F20: add time_mins and technique so the client can filter without extra queries.
--
-- New ORDER BY: fewest missing → highest pantry utilisation → highest weighted score.
-- pantry_utilisation = pantry_hits / cardinality(pantry_ids)

DROP FUNCTION IF EXISTS match_variants(uuid[], bool, int);

CREATE FUNCTION match_variants(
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
  swap_names    text[],
  status        text,
  have_main     int,
  total_main    int,
  pantry_hits   int,
  time_mins     int,
  technique     text
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
  WITH

  base_pantry AS (
    SELECT unnest(COALESCE(pantry_ids, ARRAY[]::uuid[])) AS iid
    UNION
    SELECT id FROM ingredient_master WHERE is_staple AND staples_on
  ),

  expanded_pantry AS (
    SELECT iid FROM base_pantry
    UNION
    SELECT im.parent_id
    FROM   base_pantry bp
    JOIN   ingredient_master im ON im.id = bp.iid
    WHERE  im.parent_id IS NOT NULL
    UNION
    SELECT im.id
    FROM   base_pantry bp
    JOIN   ingredient_master im ON im.parent_id = bp.iid
  ),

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
    LEFT JOIN expanded_pantry ep ON ep.iid = vi.ingredient_id
    LEFT JOIN LATERAL (
      SELECT s2.substitute_id
      FROM   substitutions s2
      WHERE  s2.ingredient_id = vi.ingredient_id
        AND  s2.quality IN ('exact', 'good')
        AND  EXISTS (
               SELECT 1 FROM expanded_pantry ep2 WHERE ep2.iid = s2.substitute_id
             )
      LIMIT 1
    ) s ON (ep.iid IS NULL)
    LEFT JOIN ingredient_master sim ON sim.id = s.substitute_id
    WHERE vi.optional = false
  ),

  stats AS (
    SELECT
      variant_id,
      COUNT(*) FILTER (WHERE NOT in_pantry AND swap_id IS NULL    )::int AS real_missing,
      COUNT(*) FILTER (WHERE NOT in_pantry AND swap_id IS NOT NULL)::int AS swap_count,
      COUNT(*) FILTER (WHERE role = 'main'                        )::int AS total_main,
      COUNT(*) FILTER (WHERE role = 'main' AND (in_pantry OR swap_id IS NOT NULL))::int AS have_main,
      COUNT(*) FILTER (WHERE in_pantry                            )::int AS pantry_hits,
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
          WHEN in_pantry           THEN 1.0
          WHEN swap_id IS NOT NULL THEN 0.7
          ELSE                          0.0
        END
      ), 0) AS score,
      array_agg(ingredient_name ORDER BY ingredient_name)
        FILTER (WHERE NOT in_pantry AND swap_id IS NULL    ) AS missing_names,
      array_agg(swap_name        ORDER BY swap_name)
        FILTER (WHERE NOT in_pantry AND swap_id IS NOT NULL) AS swap_names
    FROM classified
    GROUP BY variant_id
  )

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
    COALESCE(st.swap_names,    ARRAY[]::text[]) AS swap_names,
    v.status,
    st.have_main,
    st.total_main,
    st.pantry_hits,
    v.time_mins,
    v.technique
  FROM stats st
  JOIN variants v  ON v.id  = st.variant_id
  JOIN dishes   d  ON d.id  = v.dish_id
  LEFT JOIN groups g ON g.id = v.group_id
  WHERE st.real_missing <= max_missing
  ORDER BY
    st.real_missing ASC,
    (st.pantry_hits::float / NULLIF(cardinality(pantry_ids), 0)) DESC,
    st.score DESC;
$$;
