  -- =============================================================
  -- Row-Level Security policies
  -- Strategy: Option A — any authenticated user can read and write.
  -- This is a personal, single-owner app; auth.role() = 'authenticated'
  -- is equivalent to "owner only" because only one Supabase Auth
  -- account will ever exist. See docs/DECISIONS.md for trade-offs.
  -- =============================================================

  -- -------------------------------------------------------
  -- Enable RLS on every table
  -- -------------------------------------------------------

  ALTER TABLE areas               ENABLE ROW LEVEL SECURITY;
  ALTER TABLE groups              ENABLE ROW LEVEL SECURITY;
  ALTER TABLE group_areas         ENABLE ROW LEVEL SECURITY;
  ALTER TABLE dishes              ENABLE ROW LEVEL SECURITY;
  ALTER TABLE variants            ENABLE ROW LEVEL SECURITY;
  ALTER TABLE ingredient_master   ENABLE ROW LEVEL SECURITY;
  ALTER TABLE ingredient_aliases  ENABLE ROW LEVEL SECURITY;
  ALTER TABLE variant_ingredients ENABLE ROW LEVEL SECURITY;
  ALTER TABLE steps               ENABLE ROW LEVEL SECURITY;
  ALTER TABLE substitutions       ENABLE ROW LEVEL SECURITY;
  ALTER TABLE pantry_items        ENABLE ROW LEVEL SECURITY;
  ALTER TABLE favorites           ENABLE ROW LEVEL SECURITY;
  ALTER TABLE variant_notes       ENABLE ROW LEVEL SECURITY;
  ALTER TABLE cooked_log          ENABLE ROW LEVEL SECURITY;
  ALTER TABLE saved_swaps         ENABLE ROW LEVEL SECURITY;

  -- -------------------------------------------------------
  -- REFERENCE TABLES: read + write for any authenticated user
  -- -------------------------------------------------------

  -- areas
  CREATE POLICY "ref_read"   ON areas FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON areas FOR ALL    USING (auth.role() = 'authenticated');

  -- groups
  CREATE POLICY "ref_read"   ON groups FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON groups FOR ALL    USING (auth.role() = 'authenticated');

  -- group_areas
  CREATE POLICY "ref_read"   ON group_areas FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON group_areas FOR ALL    USING (auth.role() = 'authenticated');

  -- dishes
  CREATE POLICY "ref_read"   ON dishes FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON dishes FOR ALL    USING (auth.role() = 'authenticated');

  -- variants
  CREATE POLICY "ref_read"   ON variants FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON variants FOR ALL    USING (auth.role() = 'authenticated');

  -- ingredient_master
  CREATE POLICY "ref_read"   ON ingredient_master FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON ingredient_master FOR ALL    USING (auth.role() = 'authenticated');

  -- ingredient_aliases
  CREATE POLICY "ref_read"   ON ingredient_aliases FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON ingredient_aliases FOR ALL    USING (auth.role() = 'authenticated');

  -- variant_ingredients
  CREATE POLICY "ref_read"   ON variant_ingredients FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON variant_ingredients FOR ALL    USING (auth.role() = 'authenticated');

  -- steps
  CREATE POLICY "ref_read"   ON steps FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON steps FOR ALL    USING (auth.role() = 'authenticated');

  -- substitutions
  CREATE POLICY "ref_read"   ON substitutions FOR SELECT USING (auth.role() = 'authenticated');
  CREATE POLICY "ref_write"  ON substitutions FOR ALL    USING (auth.role() = 'authenticated');

  -- -------------------------------------------------------
  -- PERSONAL TABLES: filtered by user_id = auth.uid()
  -- -------------------------------------------------------

  -- pantry_items
  CREATE POLICY "own_data" ON pantry_items
    FOR ALL USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

  -- favorites
  CREATE POLICY "own_data" ON favorites
    FOR ALL USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

  -- variant_notes
  CREATE POLICY "own_data" ON variant_notes
    FOR ALL USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

  -- cooked_log
  CREATE POLICY "own_data" ON cooked_log
    FOR ALL USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

  -- saved_swaps
  CREATE POLICY "own_data" ON saved_swaps
    FOR ALL USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());
