-- search_variants: full-text search across dish names and variant titles (F06).
--
-- Searches dishes.name and variants.title using pg_trgm similarity and
-- Postgres full-text so that "kare", "kare-kare", and "karekare" all return
-- Kare-kare, and searching an ingredient name returns variants that use it.
--
-- result_type tells the caller whether the match was on a dish, variant, or
-- ingredient so the UI can label results correctly (F06.4).
--
-- Returns up to limit_n results ordered by relevance score.

CREATE OR REPLACE FUNCTION search_variants(
  query   text,
  limit_n int DEFAULT 20
)
RETURNS TABLE (
  variant_id    uuid,
  dish_name     text,
  variant_title text,
  group_name    text,
  status        text,
  result_type   text   -- 'dish', 'variant', or 'ingredient'
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
  WITH
  -- Normalise the query: strip punctuation (handles "kare-kare" = "karekare")
  norm AS (
    SELECT
      unaccent(lower(query))                             AS q,
      regexp_replace(unaccent(lower(query)), '[^a-z0-9 ]', '', 'g') AS q_stripped
  ),

  -- 1. Hits via dish name
  dish_hits AS (
    SELECT
      v.id            AS variant_id,
      d.name          AS dish_name,
      v.title         AS variant_title,
      g.name          AS group_name,
      v.status,
      'dish'::text    AS result_type,
      GREATEST(
        similarity(unaccent(lower(d.name)), (SELECT q         FROM norm)),
        similarity(unaccent(lower(d.name)), (SELECT q_stripped FROM norm))
      )               AS score
    FROM dishes d
    JOIN variants v ON v.dish_id = d.id
    LEFT JOIN groups g ON g.id = v.group_id
    WHERE unaccent(lower(d.name)) % (SELECT q FROM norm)
       OR unaccent(lower(d.name)) % (SELECT q_stripped FROM norm)
       OR to_tsvector('simple', unaccent(d.name))
            @@ plainto_tsquery('simple', unaccent(query))
  ),

  -- 2. Hits via variant title
  variant_hits AS (
    SELECT
      v.id            AS variant_id,
      d.name          AS dish_name,
      v.title         AS variant_title,
      g.name          AS group_name,
      v.status,
      'variant'::text AS result_type,
      GREATEST(
        similarity(unaccent(lower(v.title)), (SELECT q         FROM norm)),
        similarity(unaccent(lower(v.title)), (SELECT q_stripped FROM norm))
      )               AS score
    FROM variants v
    JOIN dishes d ON d.id = v.dish_id
    LEFT JOIN groups g ON g.id = v.group_id
    WHERE unaccent(lower(v.title)) % (SELECT q FROM norm)
       OR unaccent(lower(v.title)) % (SELECT q_stripped FROM norm)
       OR to_tsvector('simple', unaccent(v.title))
            @@ plainto_tsquery('simple', unaccent(query))
  ),

  -- 3. Hits via ingredient name or alias (F06.3)
  ingredient_hits AS (
    SELECT
      v.id               AS variant_id,
      d.name             AS dish_name,
      v.title            AS variant_title,
      g.name             AS group_name,
      v.status,
      'ingredient'::text AS result_type,
      GREATEST(
        similarity(unaccent(lower(im.name)), (SELECT q FROM norm)),
        similarity(unaccent(lower(COALESCE(ia.alias, ''))), (SELECT q FROM norm))
      )                  AS score
    FROM ingredient_master im
    LEFT JOIN ingredient_aliases ia ON ia.ingredient_id = im.id
    JOIN variant_ingredients vi ON vi.ingredient_id = im.id
    JOIN variants v  ON v.id  = vi.variant_id
    JOIN dishes   d  ON d.id  = v.dish_id
    LEFT JOIN groups g ON g.id = v.group_id
    WHERE (
      unaccent(lower(im.name))            % (SELECT q FROM norm)
      OR unaccent(lower(COALESCE(ia.alias, ''))) % (SELECT q FROM norm)
    )
  ),

  -- 4. Merge, deduplicate by variant (keep best score per variant)
  all_hits AS (
    SELECT * FROM dish_hits
    UNION ALL
    SELECT * FROM variant_hits
    UNION ALL
    SELECT * FROM ingredient_hits
  ),

  deduped AS (
    SELECT DISTINCT ON (variant_id)
      variant_id, dish_name, variant_title, group_name, status, result_type
    FROM all_hits
    ORDER BY variant_id, score DESC
  )

  SELECT variant_id, dish_name, variant_title, group_name, status, result_type
  FROM deduped
  -- re-score after deduplication for final ordering
  ORDER BY
    similarity(
      unaccent(lower(dish_name || ' ' || variant_title)),
      (SELECT q FROM norm)
    ) DESC
  LIMIT limit_n;
$$;
