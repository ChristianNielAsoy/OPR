-- search_ingredients: fuzzy, accent-insensitive ingredient lookup (F03).
--
-- Searches ingredient_master.name and ingredient_aliases.alias using pg_trgm
-- similarity so that "patatas", "papas", and "potato" all resolve to the same
-- row, and a 1-character typo still finds a match.
--
-- Returns up to limit_n results ordered by best match score.
-- matched_via is the alias text that triggered the match (or the canonical
-- name if the name itself matched) — used by the UI to show "potato (patatas)".

CREATE OR REPLACE FUNCTION search_ingredients(
  query   text,
  limit_n int  DEFAULT 10
)
RETURNS TABLE (
  id          uuid,
  name        text,
  category    text,
  parent_id   uuid,
  is_staple   bool,
  matched_via text
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
  WITH name_hits AS (
    SELECT
      im.id,
      im.name,
      im.category,
      im.parent_id,
      im.is_staple,
      im.name AS matched_via,
      similarity(
        unaccent(lower(im.name)),
        unaccent(lower(query))
      ) AS score
    FROM ingredient_master im
    WHERE unaccent(lower(im.name)) % unaccent(lower(query))
  ),

  alias_hits AS (
    SELECT
      im.id,
      im.name,
      im.category,
      im.parent_id,
      im.is_staple,
      ia.alias  AS matched_via,
      similarity(
        unaccent(lower(ia.alias)),
        unaccent(lower(query))
      ) AS score
    FROM ingredient_aliases ia
    JOIN ingredient_master im ON im.id = ia.ingredient_id
    WHERE unaccent(lower(ia.alias)) % unaccent(lower(query))
  ),

  -- merge both sources, keep the highest-scoring match per ingredient
  best AS (
    SELECT DISTINCT ON (id)
      id, name, category, parent_id, is_staple, matched_via
    FROM (
      SELECT * FROM name_hits
      UNION ALL
      SELECT * FROM alias_hits
    ) combined
    ORDER BY id, score DESC
  )

  SELECT id, name, category, parent_id, is_staple, matched_via
  FROM best
  -- re-rank the deduped set by score so callers get best matches first
  ORDER BY similarity(unaccent(lower(matched_via)), unaccent(lower(query))) DESC
  LIMIT limit_n;
$$;

-- Lower the similarity threshold slightly from the default 0.3 so that
-- short Filipino words like "patis" (5 chars) still match on 1-char typos.
-- This is a session-level suggestion; set it in supabase/config.jsonc or
-- as a migration if you want it permanent:
--   ALTER DATABASE postgres SET pg_trgm.similarity_threshold = 0.2;
