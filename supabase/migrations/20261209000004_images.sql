-- Add optional image_url columns to variants and ingredient_master.
-- Images are stored in Supabase Storage; this column holds the public URL.

ALTER TABLE variants         ADD COLUMN image_url text;
ALTER TABLE ingredient_master ADD COLUMN image_url text;

-- ── Storage buckets ───────────────────────────────────────────────────────────

INSERT INTO storage.buckets (id, name, public)
VALUES
  ('recipe-images',     'recipe-images',     true),
  ('ingredient-images', 'ingredient-images', true)
ON CONFLICT (id) DO NOTHING;

-- ── Storage RLS policies ──────────────────────────────────────────────────────
-- Public buckets → reads are open.  Writes are restricted to authenticated users.

-- recipe-images
CREATE POLICY "recipe-images: authenticated upload"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'recipe-images');

CREATE POLICY "recipe-images: public read"
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'recipe-images');

CREATE POLICY "recipe-images: authenticated update"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'recipe-images');

CREATE POLICY "recipe-images: authenticated delete"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'recipe-images');

-- ingredient-images
CREATE POLICY "ingredient-images: authenticated upload"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'ingredient-images');

CREATE POLICY "ingredient-images: public read"
  ON storage.objects FOR SELECT TO public
  USING (bucket_id = 'ingredient-images');

CREATE POLICY "ingredient-images: authenticated update"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'ingredient-images');

CREATE POLICY "ingredient-images: authenticated delete"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'ingredient-images');

-- ── Updated search_ingredients — now returns image_url ────────────────────────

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
  matched_via text,
  image_url   text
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
      im.name       AS matched_via,
      im.image_url,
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
      ia.alias      AS matched_via,
      im.image_url,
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
      id, name, category, parent_id, is_staple, matched_via, image_url
    FROM (
      SELECT * FROM name_hits
      UNION ALL
      SELECT * FROM alias_hits
    ) combined
    ORDER BY id, score DESC
  )

  SELECT id, name, category, parent_id, is_staple, matched_via, image_url
  FROM best
  ORDER BY similarity(unaccent(lower(matched_via)), unaccent(lower(query))) DESC
  LIMIT limit_n;
$$;
